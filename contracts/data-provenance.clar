;; DataProof Smart Contract - Blockchain Data Provenance System
;; Ensures dataset authenticity through immutable blockchain records
;; Version: 1.0.0

;; Constants
(define-constant CONTRACT_OWNER tx-sender)
(define-constant ERR_NOT_AUTHORIZED (err u100))
(define-constant ERR_DATASET_NOT_FOUND (err u101))
(define-constant ERR_DATASET_EXISTS (err u102))
(define-constant ERR_INVALID_HASH (err u103))
(define-constant ERR_INVALID_SIZE (err u104))
(define-constant ERR_VERIFICATION_FAILED (err u105))
(define-constant ERR_DATASET_IMMUTABLE (err u106))
(define-constant ERR_ACCESS_DENIED (err u107))
(define-constant ERR_INVALID_STATUS (err u108))

;; Status constants
(define-constant STATUS_ACTIVE u1)
(define-constant STATUS_VERIFIED u2)
(define-constant STATUS_FLAGGED u3)
(define-constant STATUS_ARCHIVED u4)

;; Data Variables
(define-data-var next-dataset-id uint u1)
(define-data-var total-datasets uint u0)
(define-data-var total-verifications uint u0)
(define-data-var contract-paused bool false)

;; Data Structures
(define-map datasets
  { dataset-id: uint }
  {
    creator: principal,
    name: (string-utf8 100),
    description: (string-utf8 500),
    data-hash: (buff 32),
    metadata-hash: (buff 32),
    size-bytes: uint,
    created-at: uint,
    updated-at: uint,
    version: uint,
    status: uint,
    verification-count: uint,
    access-level: uint
  }
)

(define-map dataset-lineage
  { dataset-id: uint }
  {
    parent-id: (optional uint),
    derivation-method: (string-utf8 100),
    transformation-hash: (buff 32),
    lineage-depth: uint
  }
)

(define-map verifications
  { dataset-id: uint, verifier: principal }
  {
    verified-at: uint,
    verification-hash: (buff 32),
    verification-method: (string-utf8 50),
    confidence-score: uint,
    notes: (string-utf8 200)
  }
)

(define-map access-permissions
  { dataset-id: uint, user: principal }
  {
    access-type: uint,
    granted-at: uint,
    expires-at: (optional uint)
  }
)

(define-map dataset-tags
  { dataset-id: uint, tag: (string-utf8 50) }
  { tagged-at: uint }
)

(define-map user-reputation
  { user: principal }
  {
    datasets-created: uint,
    verifications-performed: uint,
    reputation-score: uint,
    last-activity: uint
  }
)

;; Read-only functions

(define-read-only (get-dataset (dataset-id uint))
  (map-get? datasets { dataset-id: dataset-id })
)

(define-read-only (get-dataset-lineage (dataset-id uint))
  (map-get? dataset-lineage { dataset-id: dataset-id })
)

(define-read-only (get-verification (dataset-id uint) (verifier principal))
  (map-get? verifications { dataset-id: dataset-id, verifier: verifier })
)

(define-read-only (get-access-permission (dataset-id uint) (user principal))
  (map-get? access-permissions { dataset-id: dataset-id, user: user })
)

(define-read-only (get-user-reputation (user principal))
  (map-get? user-reputation { user: user })
)

(define-read-only (has-dataset-tag (dataset-id uint) (tag (string-utf8 50)))
  (is-some (map-get? dataset-tags { dataset-id: dataset-id, tag: tag }))
)

(define-read-only (get-next-dataset-id)
  (var-get next-dataset-id)
)

(define-read-only (get-total-datasets)
  (var-get total-datasets)
)

(define-read-only (get-total-verifications)
  (var-get total-verifications)
)

(define-read-only (is-contract-paused)
  (var-get contract-paused)
)

(define-read-only (verify-data-integrity (dataset-id uint) (provided-hash (buff 32)))
  (match (get-dataset dataset-id)
    dataset (is-eq (get data-hash dataset) provided-hash)
    false
  )
)

(define-read-only (get-dataset-verification-count (dataset-id uint))
  (match (get-dataset dataset-id)
    dataset (some (get verification-count dataset))
    none
  )
)

(define-read-only (is-dataset-verified (dataset-id uint))
  (match (get-dataset dataset-id)
    dataset (is-eq (get status dataset) STATUS_VERIFIED)
    false
  )
)

;; Private functions

(define-private (increment-dataset-id)
  (let ((current-id (var-get next-dataset-id)))
    (var-set next-dataset-id (+ current-id u1))
    current-id
  )
)

(define-private (update-user-reputation (user principal) (action (string-ascii 20)))
  (let (
    (current-rep (default-to 
      { datasets-created: u0, verifications-performed: u0, reputation-score: u0, last-activity: u0 }
      (get-user-reputation user)
    ))
  )
    (if (is-eq action "create")
      (map-set user-reputation
        { user: user }
        (merge current-rep {
          datasets-created: (+ (get datasets-created current-rep) u1),
          reputation-score: (+ (get reputation-score current-rep) u10),
          last-activity: stacks-block-height
        })
      )
      (if (is-eq action "verify")
        (map-set user-reputation
          { user: user }
          (merge current-rep {
            verifications-performed: (+ (get verifications-performed current-rep) u1),
            reputation-score: (+ (get reputation-score current-rep) u5),
            last-activity: stacks-block-height
          })
        )
        true
      )
    )
  )
)

(define-private (validate-hash (hash (buff 32)))
  (> (len hash) u0)
)

(define-private (validate-size (size uint))
  (and (> size u0) (< size u1000000000)) ;; Max 1GB
)

;; Public functions

(define-public (register-dataset 
  (name (string-utf8 100))
  (description (string-utf8 500))
  (data-hash (buff 32))
  (metadata-hash (buff 32))
  (size-bytes uint)
  (access-level uint)
  (parent-id (optional uint))
  (derivation-method (optional (string-utf8 100)))
)
  (let (
    (dataset-id (increment-dataset-id))
    (current-height stacks-block-height)
  )
    (asserts! (not (var-get contract-paused)) ERR_NOT_AUTHORIZED)
    (asserts! (validate-hash data-hash) ERR_INVALID_HASH)
    (asserts! (validate-hash metadata-hash) ERR_INVALID_HASH)
    (asserts! (validate-size size-bytes) ERR_INVALID_SIZE)
    (asserts! (<= access-level u3) ERR_INVALID_STATUS)
    
    ;; Register the dataset
    (map-set datasets
      { dataset-id: dataset-id }
      {
        creator: tx-sender,
        name: name,
        description: description,
        data-hash: data-hash,
        metadata-hash: metadata-hash,
        size-bytes: size-bytes,
        created-at: current-height,
        updated-at: current-height,
        version: u1,
        status: STATUS_ACTIVE,
        verification-count: u0,
        access-level: access-level
      }
    )
    
    ;; Set lineage if parent exists
    (match parent-id
      pid (map-set dataset-lineage
        { dataset-id: dataset-id }
        {
          parent-id: (some pid),
          derivation-method: (default-to u"direct-copy" derivation-method),
          transformation-hash: metadata-hash,
          lineage-depth: (+ u1 
            (match (get-dataset-lineage pid)
              parent-lineage (get lineage-depth parent-lineage)
              u0
            )
          )
        }
      )
      (map-set dataset-lineage
        { dataset-id: dataset-id }
        {
          parent-id: none,
          derivation-method: u"root",
          transformation-hash: data-hash,
          lineage-depth: u0
        }
      )
    )
    
    ;; Grant creator full access
    (map-set access-permissions
      { dataset-id: dataset-id, user: tx-sender }
      { access-type: u3, granted-at: current-height, expires-at: none }
    )
    
    ;; Update counters and reputation
    (var-set total-datasets (+ (var-get total-datasets) u1))
    (update-user-reputation tx-sender "create")
    
    (ok dataset-id)
  )
)

(define-public (verify-dataset 
  (dataset-id uint)
  (verification-hash (buff 32))
  (verification-method (string-utf8 50))
  (confidence-score uint)
  (notes (string-utf8 200))
)
  (let (
    (dataset (unwrap! (get-dataset dataset-id) ERR_DATASET_NOT_FOUND))
    (current-height stacks-block-height)
  )
    (asserts! (not (var-get contract-paused)) ERR_NOT_AUTHORIZED)
    (asserts! (validate-hash verification-hash) ERR_INVALID_HASH)
    (asserts! (<= confidence-score u100) ERR_INVALID_STATUS)
    (asserts! (is-none (get-verification dataset-id tx-sender)) ERR_VERIFICATION_FAILED)
    
    ;; Record verification
    (map-set verifications
      { dataset-id: dataset-id, verifier: tx-sender }
      {
        verified-at: current-height,
        verification-hash: verification-hash,
        verification-method: verification-method,
        confidence-score: confidence-score,
        notes: notes
      }
    )
    
    ;; Update dataset verification count
    (map-set datasets
      { dataset-id: dataset-id }
      (merge dataset {
        verification-count: (+ (get verification-count dataset) u1),
        updated-at: current-height,
        status: (if (>= (+ (get verification-count dataset) u1) u3) STATUS_VERIFIED STATUS_ACTIVE)
      })
    )
    
    ;; Update counters and reputation
    (var-set total-verifications (+ (var-get total-verifications) u1))
    (update-user-reputation tx-sender "verify")
    
    (ok true)
  )
)

(define-public (grant-access 
  (dataset-id uint)
  (user principal)
  (access-type uint)
  (expires-at (optional uint))
)
  (let (
    (dataset (unwrap! (get-dataset dataset-id) ERR_DATASET_NOT_FOUND))
  )
    (asserts! (is-eq tx-sender (get creator dataset)) ERR_NOT_AUTHORIZED)
    (asserts! (<= access-type u3) ERR_INVALID_STATUS)
    
    (map-set access-permissions
      { dataset-id: dataset-id, user: user }
      {
        access-type: access-type,
        granted-at: stacks-block-height,
        expires-at: expires-at
      }
    )
    
    (ok true)
  )
)

(define-public (add-dataset-tag (dataset-id uint) (tag (string-utf8 50)))
  (let (
    (dataset (unwrap! (get-dataset dataset-id) ERR_DATASET_NOT_FOUND))
  )
    (asserts! (is-eq tx-sender (get creator dataset)) ERR_NOT_AUTHORIZED)
    (asserts! (is-none (map-get? dataset-tags { dataset-id: dataset-id, tag: tag })) ERR_DATASET_EXISTS)
    
    (map-set dataset-tags
      { dataset-id: dataset-id, tag: tag }
      { tagged-at: stacks-block-height }
    )
    
    (ok true)
  )
)

(define-public (update-dataset-status (dataset-id uint) (new-status uint))
  (let (
    (dataset (unwrap! (get-dataset dataset-id) ERR_DATASET_NOT_FOUND))
  )
    (asserts! (is-eq tx-sender (get creator dataset)) ERR_NOT_AUTHORIZED)
    (asserts! (<= new-status u4) ERR_INVALID_STATUS)
    (asserts! (>= new-status u1) ERR_INVALID_STATUS)
    
    (map-set datasets
      { dataset-id: dataset-id }
      (merge dataset {
        status: new-status,
        updated-at: stacks-block-height
      })
    )
    
    (ok true)
  )
)

;; Admin functions

(define-public (pause-contract)
  (begin
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_NOT_AUTHORIZED)
    (var-set contract-paused true)
    (ok true)
  )
)

(define-public (unpause-contract)
  (begin
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_NOT_AUTHORIZED)
    (var-set contract-paused false)
    (ok true)
  )
)

;; title: data-provenance
;; version:
;; summary:
;; description:

;; traits
;;

;; token definitions
;;

;; constants
;;

;; data vars
;;

;; data maps
;;

;; public functions
;;

;; read only functions
;;

;; private functions
;;

