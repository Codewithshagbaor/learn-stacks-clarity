(define-map statements
    { user: principal, statement-id: uint}
    {
        text: (string-utf8 256),
        deadline: uint,
        created-at: uint,
        is-completed: bool,
        outcome: (optional bool)
    }
)

(define-map user-statement-count principal uint)

(define-constant ERR-NOT-FOUND (err u100))
(define-constant ERR-NOT-OWNER (err u101))
(define-constant ERR-ALREADY-COMPLETED (err u102))
(define-constant ERR-DEADLINE-NOT-REACHED (err u103))

(define-private (get-next-statement-id (user principal))
    (default-to u0 (map-get? user-statement-count user))
)

(define-public (create-statement (text (string-utf8 256)) (deadline uint))
(let
    (
        (sender tx-sender)
        (statement-id (get-next-statement-id tx-sender))
        (current-block stacks-block-height)
    )
    (map-set statements
    { user: sender, statement-id: statement-id }
    {
        text: text,
        deadline: deadline,
        created-at: current-block,
        is-completed: false,
        outcome: none
    }
    )
    (map-set user-statement-count sender (+ statement-id u1))
    (ok statement-id)
)
)

(define-read-only (get-statement (user principal) (statement-id uint))
    (map-get? statements
        { user: user, statement-id: statement-id}
    )
)
