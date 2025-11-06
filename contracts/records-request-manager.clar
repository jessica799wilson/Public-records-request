;; Records Request Manager Smart Contract
;; Process public records requests, retrieve documents, coordinate redactions, track deadlines, and ensure compliance

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-unauthorized (err u102))
(define-constant err-invalid-status (err u103))
(define-constant err-deadline-passed (err u104))
(define-constant err-already-processed (err u105))
(define-constant err-invalid-extension (err u106))

;; Request Status Constants
(define-constant status-submitted u1)
(define-constant status-under-review u2)
(define-constant status-documents-retrieved u3)
(define-constant status-redaction-in-progress u4)
(define-constant status-ready-for-release u5)
(define-constant status-released u6)
(define-constant status-denied u7)
(define-constant status-closed u8)

;; Data Variables
(define-data-var request-id-nonce uint u0)
(define-data-var document-id-nonce uint u0)
(define-data-var redaction-id-nonce uint u0)

;; Data Maps
(define-map agency-officials principal bool)
(define-map records-officers principal bool)

(define-map public-requests
    uint
    {
        requester: principal,
        requester-name: (string-ascii 100),
        request-description: (string-ascii 1000),
        request-type: (string-ascii 50),
        submission-date: uint,
        statutory-deadline: uint,
        current-status: uint,
        assigned-officer: (optional principal),
        priority-level: uint,
        is-expedited: bool,
        extension-granted: bool,
        extended-deadline: (optional uint)
    }
)

(define-map retrieved-documents
    uint
    {
        request-id: uint,
        document-type: (string-ascii 100),
        document-title: (string-ascii 200),
        retrieval-date: uint,
        retrieved-by: principal,
        requires-redaction: bool,
        redaction-complete: bool,
        is-sensitive: bool,
        page-count: uint
    }
)

(define-map redaction-records
    uint
    {
        document-id: uint,
        redaction-type: (string-ascii 100),
        legal-exemption: (string-ascii 200),
        redacted-sections: (string-ascii 500),
        reviewer: principal,
        review-date: uint,
        approval-status: bool,
        justification: (string-ascii 500)
    }
)

(define-map deadline-tracking
    uint
    {
        request-id: uint,
        original-deadline: uint,
        days-remaining: int,
        extension-count: uint,
        compliance-status: bool,
        last-updated: uint
    }
)

(define-map release-approvals
    uint
    {
        request-id: uint,
        documents-count: uint,
        approved-by: principal,
        approval-date: uint,
        release-type: (string-ascii 50),
        release-notes: (string-ascii 500),
        is-partial-release: bool
    }
)

(define-map request-timeline
    {request-id: uint, event-index: uint}
    {
        event-type: (string-ascii 100),
        event-description: (string-ascii 300),
        actor: principal,
        timestamp: uint
    }
)

(define-map request-event-count uint uint)

;; Authorization Functions
(define-public (add-agency-official (official principal))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (ok (map-set agency-officials official true))
    )
)

(define-public (add-records-officer (officer principal))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (ok (map-set records-officers officer true))
    )
)

(define-read-only (is-agency-official (official principal))
    (default-to false (map-get? agency-officials official))
)

(define-read-only (is-records-officer (officer principal))
    (default-to false (map-get? records-officers officer))
)

;; Request Submission
(define-public (submit-request
    (requester-name (string-ascii 100))
    (request-description (string-ascii 1000))
    (request-type (string-ascii 50))
    (is-expedited bool)
    (priority-level uint)
)
    (let
        (
            (new-request-id (+ (var-get request-id-nonce) u1))
            (deadline (+ block-height u1440))
        )
        (map-set public-requests new-request-id
            {
                requester: tx-sender,
                requester-name: requester-name,
                request-description: request-description,
                request-type: request-type,
                submission-date: block-height,
                statutory-deadline: deadline,
                current-status: status-submitted,
                assigned-officer: none,
                priority-level: priority-level,
                is-expedited: is-expedited,
                extension-granted: false,
                extended-deadline: none
            }
        )
        
        (map-set deadline-tracking new-request-id
            {
                request-id: new-request-id,
                original-deadline: deadline,
                days-remaining: 1440,
                extension-count: u0,
                compliance-status: true,
                last-updated: block-height
            }
        )
        
        (map-set request-event-count new-request-id u0)
        (unwrap-panic (add-timeline-event new-request-id "Request Submitted" "Public records request submitted by citizen" tx-sender))
        
        (var-set request-id-nonce new-request-id)
        (ok new-request-id)
    )
)

;; Assign Request to Officer
(define-public (assign-request (request-id uint) (officer principal))
    (let
        (
            (request (unwrap! (map-get? public-requests request-id) err-not-found))
        )
        (asserts! (is-agency-official tx-sender) err-unauthorized)
        (asserts! (is-records-officer officer) err-unauthorized)
        (asserts! (is-eq (get current-status request) status-submitted) err-invalid-status)
        
        (map-set public-requests request-id
            (merge request {
                assigned-officer: (some officer),
                current-status: status-under-review
            })
        )
        
        (unwrap-panic (add-timeline-event request-id "Request Assigned" "Request assigned to records officer" tx-sender))
        (ok true)
    )
)

;; Document Retrieval
(define-public (record-document-retrieval
    (request-id uint)
    (document-type (string-ascii 100))
    (document-title (string-ascii 200))
    (requires-redaction bool)
    (is-sensitive bool)
    (page-count uint)
)
    (let
        (
            (request (unwrap! (map-get? public-requests request-id) err-not-found))
            (new-doc-id (+ (var-get document-id-nonce) u1))
        )
        (asserts! (is-records-officer tx-sender) err-unauthorized)
        (asserts! (is-eq (get current-status request) status-under-review) err-invalid-status)
        
        (map-set retrieved-documents new-doc-id
            {
                request-id: request-id,
                document-type: document-type,
                document-title: document-title,
                retrieval-date: block-height,
                retrieved-by: tx-sender,
                requires-redaction: requires-redaction,
                redaction-complete: (not requires-redaction),
                is-sensitive: is-sensitive,
                page-count: page-count
            }
        )
        
        (map-set public-requests request-id
            (merge request {current-status: status-documents-retrieved})
        )
        
        (var-set document-id-nonce new-doc-id)
        (unwrap-panic (add-timeline-event request-id "Documents Retrieved" "Relevant documents located and retrieved" tx-sender))
        (ok new-doc-id)
    )
)

;; Redaction Management
(define-public (record-redaction
    (document-id uint)
    (redaction-type (string-ascii 100))
    (legal-exemption (string-ascii 200))
    (redacted-sections (string-ascii 500))
    (justification (string-ascii 500))
)
    (let
        (
            (document (unwrap! (map-get? retrieved-documents document-id) err-not-found))
            (request (unwrap! (map-get? public-requests (get request-id document)) err-not-found))
            (new-redaction-id (+ (var-get redaction-id-nonce) u1))
        )
        (asserts! (is-agency-official tx-sender) err-unauthorized)
        (asserts! (get requires-redaction document) err-invalid-status)
        
        (map-set redaction-records new-redaction-id
            {
                document-id: document-id,
                redaction-type: redaction-type,
                legal-exemption: legal-exemption,
                redacted-sections: redacted-sections,
                reviewer: tx-sender,
                review-date: block-height,
                approval-status: true,
                justification: justification
            }
        )
        
        (map-set retrieved-documents document-id
            (merge document {redaction-complete: true})
        )
        
        (map-set public-requests (get request-id document)
            (merge request {current-status: status-redaction-in-progress})
        )
        
        (var-set redaction-id-nonce new-redaction-id)
        (unwrap-panic (add-timeline-event (get request-id document) "Redaction Complete" "Document redaction reviewed and approved" tx-sender))
        (ok new-redaction-id)
    )
)

;; Mark Ready for Release
(define-public (mark-ready-for-release (request-id uint))
    (let
        (
            (request (unwrap! (map-get? public-requests request-id) err-not-found))
        )
        (asserts! (is-agency-official tx-sender) err-unauthorized)
        (asserts! (or
            (is-eq (get current-status request) status-documents-retrieved)
            (is-eq (get current-status request) status-redaction-in-progress)
        ) err-invalid-status)
        
        (map-set public-requests request-id
            (merge request {current-status: status-ready-for-release})
        )
        
        (unwrap-panic (add-timeline-event request-id "Ready for Release" "Documents prepared and ready for release" tx-sender))
        (ok true)
    )
)

;; Approve Release
(define-public (approve-release
    (request-id uint)
    (documents-count uint)
    (release-type (string-ascii 50))
    (release-notes (string-ascii 500))
    (is-partial-release bool)
)
    (let
        (
            (request (unwrap! (map-get? public-requests request-id) err-not-found))
        )
        (asserts! (is-agency-official tx-sender) err-unauthorized)
        (asserts! (is-eq (get current-status request) status-ready-for-release) err-invalid-status)
        
        (map-set release-approvals request-id
            {
                request-id: request-id,
                documents-count: documents-count,
                approved-by: tx-sender,
                approval-date: block-height,
                release-type: release-type,
                release-notes: release-notes,
                is-partial-release: is-partial-release
            }
        )
        
        (map-set public-requests request-id
            (merge request {current-status: status-released})
        )
        
        (unwrap-panic (add-timeline-event request-id "Release Approved" "Documents approved and released to requester" tx-sender))
        (ok true)
    )
)

;; Request Extension
(define-public (request-deadline-extension (request-id uint) (additional-days uint) (reason (string-ascii 300)))
    (let
        (
            (request (unwrap! (map-get? public-requests request-id) err-not-found))
            (tracking (unwrap! (map-get? deadline-tracking request-id) err-not-found))
            (new-deadline (+ (get statutory-deadline request) additional-days))
        )
        (asserts! (is-agency-official tx-sender) err-unauthorized)
        (asserts! (not (get extension-granted request)) err-already-processed)
        (asserts! (< block-height (get statutory-deadline request)) err-deadline-passed)
        
        (map-set public-requests request-id
            (merge request {
                extension-granted: true,
                extended-deadline: (some new-deadline)
            })
        )
        
        (map-set deadline-tracking request-id
            (merge tracking {
                extension-count: (+ (get extension-count tracking) u1),
                last-updated: block-height
            })
        )
        
        (unwrap-panic (add-timeline-event request-id "Extension Granted" reason tx-sender))
        (ok new-deadline)
    )
)

;; Deny Request
(define-public (deny-request (request-id uint) (denial-reason (string-ascii 300)))
    (let
        (
            (request (unwrap! (map-get? public-requests request-id) err-not-found))
        )
        (asserts! (is-agency-official tx-sender) err-unauthorized)
        
        (map-set public-requests request-id
            (merge request {current-status: status-denied})
        )
        
        (unwrap-panic (add-timeline-event request-id "Request Denied" denial-reason tx-sender))
        (ok true)
    )
)

;; Timeline Management
(define-private (add-timeline-event
    (request-id uint)
    (event-type (string-ascii 100))
    (event-description (string-ascii 300))
    (actor principal)
)
    (let
        (
            (current-count (default-to u0 (map-get? request-event-count request-id)))
            (new-count (+ current-count u1))
        )
        (map-set request-timeline
            {request-id: request-id, event-index: new-count}
            {
                event-type: event-type,
                event-description: event-description,
                actor: actor,
                timestamp: block-height
            }
        )
        (map-set request-event-count request-id new-count)
        (ok true)
    )
)

;; Read-only Functions
(define-read-only (get-request-details (request-id uint))
    (ok (unwrap! (map-get? public-requests request-id) err-not-found))
)

(define-read-only (get-document-details (document-id uint))
    (ok (unwrap! (map-get? retrieved-documents document-id) err-not-found))
)

(define-read-only (get-redaction-record (redaction-id uint))
    (ok (unwrap! (map-get? redaction-records redaction-id) err-not-found))
)

(define-read-only (get-deadline-info (request-id uint))
    (ok (unwrap! (map-get? deadline-tracking request-id) err-not-found))
)

(define-read-only (get-release-approval (request-id uint))
    (ok (unwrap! (map-get? release-approvals request-id) err-not-found))
)

(define-read-only (get-timeline-event (request-id uint) (event-index uint))
    (ok (unwrap! (map-get? request-timeline {request-id: request-id, event-index: event-index}) err-not-found))
)

(define-read-only (get-event-count (request-id uint))
    (ok (default-to u0 (map-get? request-event-count request-id)))
)

(define-read-only (get-current-nonce)
    (ok (var-get request-id-nonce))
)

