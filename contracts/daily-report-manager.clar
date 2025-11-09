;; Daily Report Manager
;; Manages construction site daily reports including workforce, equipment, weather, and progress tracking

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-authorized (err u101))
(define-constant err-not-found (err u102))
(define-constant err-already-exists (err u103))
(define-constant err-invalid-input (err u104))
(define-constant err-report-closed (err u105))

;; Data Variables
(define-data-var site-counter uint u0)
(define-data-var report-counter uint u0)
(define-data-var worker-log-counter uint u0)
(define-data-var equipment-log-counter uint u0)
(define-data-var progress-entry-counter uint u0)

;; Data Maps

;; Construction Sites
(define-map sites
    { site-id: uint }
    {
        name: (string-ascii 100),
        location: (string-ascii 200),
        contractor: (string-ascii 100),
        project-phase: (string-ascii 50),
        is-active: bool,
        manager: principal
    }
)

;; Daily Reports
(define-map daily-reports
    { report-id: uint }
    {
        site-id: uint,
        report-date: uint,
        weather-temp: int,
        weather-conditions: (string-ascii 100),
        weather-wind: uint,
        summary: (string-ascii 500),
        total-workers: uint,
        total-equipment: uint,
        is-closed: bool,
        created-by: principal,
        created-at: uint
    }
)

;; Worker Attendance Logs
(define-map worker-logs
    { log-id: uint }
    {
        report-id: uint,
        worker-id: (string-ascii 50),
        worker-name: (string-ascii 100),
        trade: (string-ascii 50),
        hours-worked: uint,
        overtime-hours: uint,
        tasks-completed: (string-ascii 300),
        logged-by: principal
    }
)

;; Equipment Usage Logs
(define-map equipment-logs
    { log-id: uint }
    {
        report-id: uint,
        equipment-id: (string-ascii 50),
        equipment-type: (string-ascii 50),
        hours-used: uint,
        operator-id: (string-ascii 50),
        fuel-consumed: uint,
        maintenance-notes: (string-ascii 200),
        logged-by: principal
    }
)

;; Progress Entries
(define-map progress-entries
    { entry-id: uint }
    {
        report-id: uint,
        activity: (string-ascii 200),
        quantity-completed: uint,
        unit-measure: (string-ascii 20),
        location-detail: (string-ascii 100),
        inspector-id: (string-ascii 50),
        quality-rating: uint,
        notes: (string-ascii 300)
    }
)

;; Authorization map for supervisors and managers
(define-map authorized-users
    { user: principal }
    { 
        authorized: bool,
        role: (string-ascii 20)
    }
)

;; Site access map
(define-map site-access
    { site-id: uint, user: principal }
    { has-access: bool }
)

;; Read-only functions

(define-read-only (get-site (site-id uint))
    (map-get? sites { site-id: site-id })
)

(define-read-only (get-daily-report (report-id uint))
    (map-get? daily-reports { report-id: report-id })
)

(define-read-only (get-worker-log (log-id uint))
    (map-get? worker-logs { log-id: log-id })
)

(define-read-only (get-equipment-log (log-id uint))
    (map-get? equipment-logs { log-id: log-id })
)

(define-read-only (get-progress-entry (entry-id uint))
    (map-get? progress-entries { entry-id: entry-id })
)

(define-read-only (is-authorized (user principal))
    (default-to false (get authorized (map-get? authorized-users { user: user })))
)

(define-read-only (has-site-access (site-id uint) (user principal))
    (default-to false (get has-access (map-get? site-access { site-id: site-id, user: user })))
)

(define-read-only (get-user-role (user principal))
    (match (map-get? authorized-users { user: user })
        auth-data (some (get role auth-data))
        none
    )
)

;; Public functions

;; Register a new construction site
(define-public (register-site 
    (name (string-ascii 100))
    (location (string-ascii 200))
    (contractor (string-ascii 100))
    (project-phase (string-ascii 50)))
    (let
        (
            (new-site-id (+ (var-get site-counter) u1))
        )
        (asserts! (or (is-eq tx-sender contract-owner) (is-authorized tx-sender)) err-not-authorized)
        
        (map-set sites
            { site-id: new-site-id }
            {
                name: name,
                location: location,
                contractor: contractor,
                project-phase: project-phase,
                is-active: true,
                manager: tx-sender
            }
        )
        
        (map-set site-access
            { site-id: new-site-id, user: tx-sender }
            { has-access: true }
        )
        
        (var-set site-counter new-site-id)
        (ok new-site-id)
    )
)

;; Create a new daily report
(define-public (create-daily-report
    (site-id uint)
    (report-date uint)
    (weather-temp int)
    (weather-conditions (string-ascii 100))
    (weather-wind uint)
    (summary (string-ascii 500)))
    (let
        (
            (site (unwrap! (get-site site-id) err-not-found))
            (new-report-id (+ (var-get report-counter) u1))
        )
        (asserts! (is-authorized tx-sender) err-not-authorized)
        (asserts! (or (has-site-access site-id tx-sender) (is-eq tx-sender (get manager site))) err-not-authorized)
        (asserts! (get is-active site) err-invalid-input)
        
        (map-set daily-reports
            { report-id: new-report-id }
            {
                site-id: site-id,
                report-date: report-date,
                weather-temp: weather-temp,
                weather-conditions: weather-conditions,
                weather-wind: weather-wind,
                summary: summary,
                total-workers: u0,
                total-equipment: u0,
                is-closed: false,
                created-by: tx-sender,
                created-at: report-date
            }
        )
        
        (var-set report-counter new-report-id)
        (ok new-report-id)
    )
)

;; Log worker attendance
(define-public (log-worker-attendance
    (report-id uint)
    (worker-id (string-ascii 50))
    (worker-name (string-ascii 100))
    (trade (string-ascii 50))
    (hours-worked uint)
    (overtime-hours uint)
    (tasks-completed (string-ascii 300)))
    (let
        (
            (report (unwrap! (get-daily-report report-id) err-not-found))
            (new-log-id (+ (var-get worker-log-counter) u1))
        )
        (asserts! (is-authorized tx-sender) err-not-authorized)
        (asserts! (not (get is-closed report)) err-report-closed)
        (asserts! (<= hours-worked u24) err-invalid-input)
        
        (map-set worker-logs
            { log-id: new-log-id }
            {
                report-id: report-id,
                worker-id: worker-id,
                worker-name: worker-name,
                trade: trade,
                hours-worked: hours-worked,
                overtime-hours: overtime-hours,
                tasks-completed: tasks-completed,
                logged-by: tx-sender
            }
        )
        
        (map-set daily-reports
            { report-id: report-id }
            (merge report { total-workers: (+ (get total-workers report) u1) })
        )
        
        (var-set worker-log-counter new-log-id)
        (ok new-log-id)
    )
)

;; Record equipment usage
(define-public (record-equipment-usage
    (report-id uint)
    (equipment-id (string-ascii 50))
    (equipment-type (string-ascii 50))
    (hours-used uint)
    (operator-id (string-ascii 50))
    (fuel-consumed uint)
    (maintenance-notes (string-ascii 200)))
    (let
        (
            (report (unwrap! (get-daily-report report-id) err-not-found))
            (new-log-id (+ (var-get equipment-log-counter) u1))
        )
        (asserts! (is-authorized tx-sender) err-not-authorized)
        (asserts! (not (get is-closed report)) err-report-closed)
        (asserts! (<= hours-used u24) err-invalid-input)
        
        (map-set equipment-logs
            { log-id: new-log-id }
            {
                report-id: report-id,
                equipment-id: equipment-id,
                equipment-type: equipment-type,
                hours-used: hours-used,
                operator-id: operator-id,
                fuel-consumed: fuel-consumed,
                maintenance-notes: maintenance-notes,
                logged-by: tx-sender
            }
        )
        
        (map-set daily-reports
            { report-id: report-id }
            (merge report { total-equipment: (+ (get total-equipment report) u1) })
        )
        
        (var-set equipment-log-counter new-log-id)
        (ok new-log-id)
    )
)

;; Document progress
(define-public (document-progress
    (report-id uint)
    (activity (string-ascii 200))
    (quantity-completed uint)
    (unit-measure (string-ascii 20))
    (location-detail (string-ascii 100))
    (inspector-id (string-ascii 50))
    (quality-rating uint)
    (notes (string-ascii 300)))
    (let
        (
            (report (unwrap! (get-daily-report report-id) err-not-found))
            (new-entry-id (+ (var-get progress-entry-counter) u1))
        )
        (asserts! (is-authorized tx-sender) err-not-authorized)
        (asserts! (not (get is-closed report)) err-report-closed)
        (asserts! (<= quality-rating u100) err-invalid-input)
        
        (map-set progress-entries
            { entry-id: new-entry-id }
            {
                report-id: report-id,
                activity: activity,
                quantity-completed: quantity-completed,
                unit-measure: unit-measure,
                location-detail: location-detail,
                inspector-id: inspector-id,
                quality-rating: quality-rating,
                notes: notes
            }
        )
        
        (var-set progress-entry-counter new-entry-id)
        (ok new-entry-id)
    )
)

;; Close daily report
(define-public (close-daily-report (report-id uint))
    (let
        (
            (report (unwrap! (get-daily-report report-id) err-not-found))
        )
        (asserts! (is-authorized tx-sender) err-not-authorized)
        (asserts! (not (get is-closed report)) err-report-closed)
        
        (ok (map-set daily-reports
            { report-id: report-id }
            (merge report { is-closed: true })
        ))
    )
)

;; Update report summary
(define-public (update-report-summary (report-id uint) (new-summary (string-ascii 500)))
    (let
        (
            (report (unwrap! (get-daily-report report-id) err-not-found))
        )
        (asserts! (is-authorized tx-sender) err-not-authorized)
        (asserts! (not (get is-closed report)) err-report-closed)
        
        (ok (map-set daily-reports
            { report-id: report-id }
            (merge report { summary: new-summary })
        ))
    )
)

;; Authorize user
(define-public (authorize-user (user principal) (role (string-ascii 20)))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (ok (map-set authorized-users 
            { user: user } 
            { authorized: true, role: role }
        ))
    )
)

;; Revoke user authorization
(define-public (revoke-user (user principal))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (ok (map-set authorized-users 
            { user: user } 
            { authorized: false, role: "" }
        ))
    )
)

;; Grant site access
(define-public (grant-site-access (site-id uint) (user principal))
    (let
        (
            (site (unwrap! (get-site site-id) err-not-found))
        )
        (asserts! (or (is-eq tx-sender contract-owner) (is-eq tx-sender (get manager site))) err-not-authorized)
        
        (ok (map-set site-access
            { site-id: site-id, user: user }
            { has-access: true }
        ))
    )
)

;; Revoke site access
(define-public (revoke-site-access (site-id uint) (user principal))
    (let
        (
            (site (unwrap! (get-site site-id) err-not-found))
        )
        (asserts! (or (is-eq tx-sender contract-owner) (is-eq tx-sender (get manager site))) err-not-authorized)
        
        (ok (map-set site-access
            { site-id: site-id, user: user }
            { has-access: false }
        ))
    )
)

;; Update site status
(define-public (update-site-status (site-id uint) (is-active bool))
    (let
        (
            (site (unwrap! (get-site site-id) err-not-found))
        )
        (asserts! (or (is-eq tx-sender contract-owner) (is-eq tx-sender (get manager site))) err-not-authorized)
        
        (ok (map-set sites
            { site-id: site-id }
            (merge site { is-active: is-active })
        ))
    )
)
