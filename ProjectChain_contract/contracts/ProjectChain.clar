;; title: ProjectChain
;; version: 1.0.0
;; summary: Public works approval protocol for municipal construction
;; description: A smart contract for managing municipal construction project approvals,
;; tracking project status, milestones, and authority management.

;; traits
;;

;; token definitions
;;

;; constants
;;
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-authorized (err u101))
(define-constant err-project-not-found (err u102))
(define-constant err-project-already-exists (err u103))
(define-constant err-invalid-status (err u104))
(define-constant err-already-approved (err u105))
(define-constant err-already-rejected (err u106))
(define-constant err-not-authority (err u107))
(define-constant err-authority-already-exists (err u108))
(define-constant err-milestone-not-found (err u109))

;; Project status codes
(define-constant status-pending u0)
(define-constant status-approved u1)
(define-constant status-rejected u2)
(define-constant status-in-progress u3)
(define-constant status-completed u4)

;; data vars
;;
(define-data-var project-counter uint u0)
(define-data-var milestone-counter uint u0)

;; data maps
;;

;; Map of municipal authorities
(define-map authorities principal bool)

;; Map of projects
(define-map projects
    uint
    {
        name: (string-ascii 100),
        description: (string-ascii 500),
        proposer: principal,
        estimated-cost: uint,
        location: (string-ascii 200),
        status: uint,
        approved-by: (optional principal),
        created-at: uint,
        updated-at: uint
    }
)

;; Map of project milestones
(define-map milestones
    uint
    {
        project-id: uint,
        description: (string-ascii 300),
        completed: bool,
        completed-by: (optional principal),
        completed-at: (optional uint),
        created-at: uint
    }
)

;; Map to track approvals per project
(define-map project-approvals
    { project-id: uint, authority: principal }
    bool
)

;; public functions
;;

;; Initialize contract owner as first authority
(begin
    (map-set authorities contract-owner true)
)

;; Add a municipal authority (only contract owner)
(define-public (add-authority (authority principal))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (asserts! (is-none (map-get? authorities authority)) err-authority-already-exists)
        (ok (map-set authorities authority true))
    )
)

;; Remove a municipal authority (only contract owner)
(define-public (remove-authority (authority principal))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (asserts! (not (is-eq authority contract-owner)) err-not-authorized)
        (ok (map-delete authorities authority))
    )
)

;; Submit a new construction project proposal
(define-public (submit-project
    (name (string-ascii 100))
    (description (string-ascii 500))
    (estimated-cost uint)
    (location (string-ascii 200))
)
    (let
        (
            (project-id (+ (var-get project-counter) u1))
        )
        (asserts! (is-none (map-get? projects project-id)) err-project-already-exists)
        (map-set projects project-id {
            name: name,
            description: description,
            proposer: tx-sender,
            estimated-cost: estimated-cost,
            location: location,
            status: status-pending,
            approved-by: none,
            created-at: stacks-block-height,
            updated-at: stacks-block-height
        })
        (var-set project-counter project-id)
        (ok project-id)
    )
)

;; Approve a project (only authorities)
(define-public (approve-project (project-id uint))
    (let
        (
            (project (unwrap! (map-get? projects project-id) err-project-not-found))
        )
        (asserts! (is-authority tx-sender) err-not-authority)
        (asserts! (is-eq (get status project) status-pending) err-invalid-status)
        (map-set projects project-id
            (merge project {
                status: status-approved,
                approved-by: (some tx-sender),
                updated-at: stacks-block-height
            })
        )
        (map-set project-approvals { project-id: project-id, authority: tx-sender } true)
        (ok true)
    )
)

;; Reject a project (only authorities)
(define-public (reject-project (project-id uint))
    (let
        (
            (project (unwrap! (map-get? projects project-id) err-project-not-found))
        )
        (asserts! (is-authority tx-sender) err-not-authority)
        (asserts! (is-eq (get status project) status-pending) err-invalid-status)
        (map-set projects project-id
            (merge project {
                status: status-rejected,
                approved-by: (some tx-sender),
                updated-at: stacks-block-height
            })
        )
        (ok true)
    )
)

;; Start project construction (only proposer after approval)
(define-public (start-project (project-id uint))
    (let
        (
            (project (unwrap! (map-get? projects project-id) err-project-not-found))
        )
        (asserts! (is-eq tx-sender (get proposer project)) err-not-authorized)
        (asserts! (is-eq (get status project) status-approved) err-invalid-status)
        (map-set projects project-id
            (merge project {
                status: status-in-progress,
                updated-at: stacks-block-height
            })
        )
        (ok true)
    )
)

;; Complete a project (only proposer)
(define-public (complete-project (project-id uint))
    (let
        (
            (project (unwrap! (map-get? projects project-id) err-project-not-found))
        )
        (asserts! (is-eq tx-sender (get proposer project)) err-not-authorized)
        (asserts! (is-eq (get status project) status-in-progress) err-invalid-status)
        (map-set projects project-id
            (merge project {
                status: status-completed,
                updated-at: stacks-block-height
            })
        )
        (ok true)
    )
)

;; Add a milestone to a project
(define-public (add-milestone
    (project-id uint)
    (description (string-ascii 300))
)
    (let
        (
            (project (unwrap! (map-get? projects project-id) err-project-not-found))
            (milestone-id (+ (var-get milestone-counter) u1))
        )
        (asserts!
            (or
                (is-eq tx-sender (get proposer project))
                (is-authority tx-sender)
            )
            err-not-authorized
        )
        (map-set milestones milestone-id {
            project-id: project-id,
            description: description,
            completed: false,
            completed-by: none,
            completed-at: none,
            created-at: stacks-block-height
        })
        (var-set milestone-counter milestone-id)
        (ok milestone-id)
    )
)

;; Mark a milestone as completed
(define-public (complete-milestone (milestone-id uint))
    (let
        (
            (milestone (unwrap! (map-get? milestones milestone-id) err-milestone-not-found))
            (project (unwrap! (map-get? projects (get project-id milestone)) err-project-not-found))
        )
        (asserts! (is-eq tx-sender (get proposer project)) err-not-authorized)
        (map-set milestones milestone-id
            (merge milestone {
                completed: true,
                completed-by: (some tx-sender),
                completed-at: (some stacks-block-height)
            })
        )
        (ok true)
    )
)

;; read only functions
;;

;; Check if an address is an authority
(define-read-only (is-authority (address principal))
    (default-to false (map-get? authorities address))
)

;; Get project details
(define-read-only (get-project (project-id uint))
    (ok (map-get? projects project-id))
)

;; Get milestone details
(define-read-only (get-milestone (milestone-id uint))
    (ok (map-get? milestones milestone-id))
)

;; Get current project counter
(define-read-only (get-project-count)
    (ok (var-get project-counter))
)

;; Get current milestone counter
(define-read-only (get-milestone-count)
    (ok (var-get milestone-counter))
)

;; Check if authority approved a specific project
(define-read-only (has-approved (project-id uint) (authority principal))
    (default-to false (map-get? project-approvals { project-id: project-id, authority: authority }))
)

;; Get contract owner
(define-read-only (get-contract-owner)
    (ok contract-owner)
)

;; private functions
;;
