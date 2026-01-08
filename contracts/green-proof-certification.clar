;; GreenProof - Renewable Energy Certification System
;; A decentralized platform for verifying and tracking renewable energy certificates

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-unauthorized (err u102))
(define-constant err-already-exists (err u103))
(define-constant err-invalid-input (err u104))
(define-constant err-not-authority (err u105))
(define-constant err-not-verified (err u106))
(define-constant err-already-retired (err u107))
(define-constant err-not-owner (err u108))
(define-constant err-invalid-energy-type (err u109))
(define-constant err-zero-amount (err u110))

;; Energy type constants
(define-constant energy-type-solar u1)
(define-constant energy-type-wind u2)
(define-constant energy-type-hydro u3)
(define-constant energy-type-geothermal u4)
(define-constant energy-type-biomass u5)

;; Certificate status constants
(define-constant status-pending u1)
(define-constant status-verified u2)
(define-constant status-transferred u3)
(define-constant status-retired u4)

;; Data Variables
(define-data-var certificate-nonce uint u0)
(define-data-var producer-nonce uint u0)

;; Data Maps

;; Producer registry - stores information about energy producers
(define-map producers
  principal
  {
    producer-id: uint,
    name: (string-ascii 100),
    facility-type: uint,
    location: (string-ascii 100),
    capacity-mwh: uint,
    registered-at: uint,
    active: bool,
    total-certificates: uint
  }
)

;; Certificate registry - stores renewable energy certificates
(define-map certificates
  uint
  {
    certificate-id: uint,
    producer: principal,
    owner: principal,
    energy-type: uint,
    energy-amount-mwh: uint,
    generation-start: uint,
    generation-end: uint,
    issued-at: uint,
    verified-at: (optional uint),
    verified-by: (optional principal),
    status: uint,
    retired: bool,
    retired-at: (optional uint),
    retired-by: (optional principal),
    metadata-uri: (optional (string-ascii 256))
  }
)

;; Certification authorities registry
(define-map certification-authorities
  principal
  {
    authority-name: (string-ascii 100),
    registered-at: uint,
    active: bool,
    certificates-verified: uint
  }
)

;; Producer certificate index - maps producer to their certificate IDs
(define-map producer-certificates
  { producer: principal, index: uint }
  uint
)

;; Certificate ownership history
(define-map certificate-transfers
  { certificate-id: uint, transfer-index: uint }
  {
    from: principal,
    to: principal,
    transferred-at: uint
  }
)

;; Transfer count per certificate
(define-map certificate-transfer-count
  uint
  uint
)

;; Private Functions

;; Validate energy type
(define-private (is-valid-energy-type (energy-type uint))
  (or
    (is-eq energy-type energy-type-solar)
    (or
      (is-eq energy-type energy-type-wind)
      (or
        (is-eq energy-type energy-type-hydro)
        (or
          (is-eq energy-type energy-type-geothermal)
          (is-eq energy-type energy-type-biomass)
        )
      )
    )
  )
)

;; Check if caller is contract owner
(define-private (is-contract-owner)
  (is-eq tx-sender contract-owner)
)

;; Check if caller is a certification authority
(define-private (is-certification-authority (caller principal))
  (match (map-get? certification-authorities caller)
    authority (get active authority)
    false
  )
)

;; Increment certificate nonce
(define-private (increment-certificate-nonce)
  (let ((current-nonce (var-get certificate-nonce)))
    (var-set certificate-nonce (+ current-nonce u1))
    current-nonce
  )
)

;; Increment producer nonce
(define-private (increment-producer-nonce)
  (let ((current-nonce (var-get producer-nonce)))
    (var-set producer-nonce (+ current-nonce u1))
    current-nonce
  )
)

;; Public Functions

;; Register a new energy producer
(define-public (register-producer 
  (name (string-ascii 100))
  (facility-type uint)
  (location (string-ascii 100))
  (capacity-mwh uint)
)
  (let
    (
      (caller tx-sender)
      (producer-id (increment-producer-nonce))
    )
    ;; Check if producer already registered
    (asserts! (is-none (map-get? producers caller)) err-already-exists)
    ;; Validate energy type
    (asserts! (is-valid-energy-type facility-type) err-invalid-energy-type)
    ;; Validate capacity
    (asserts! (> capacity-mwh u0) err-zero-amount)
    
    ;; Register producer
    (ok (map-set producers caller {
      producer-id: producer-id,
      name: name,
      facility-type: facility-type,
      location: location,
      capacity-mwh: capacity-mwh,
      registered-at: stacks-block-height,
      active: true,
      total-certificates: u0
    }))
  )
)

;; Register a certification authority (only contract owner)
(define-public (register-authority
  (authority principal)
  (authority-name (string-ascii 100))
)
  (begin
    ;; Only contract owner can register authorities
    (asserts! (is-contract-owner) err-owner-only)
    ;; Check if authority already registered
    (asserts! (is-none (map-get? certification-authorities authority)) err-already-exists)
    
    ;; Register authority
    (ok (map-set certification-authorities authority {
      authority-name: authority-name,
      registered-at: stacks-block-height,
      active: true,
      certificates-verified: u0
    }))
  )
)

;; Issue a renewable energy certificate
(define-public (issue-certificate
  (energy-type uint)
  (energy-amount-mwh uint)
  (generation-start uint)
  (generation-end uint)
  (metadata-uri (optional (string-ascii 256)))
)
  (let
    (
      (caller tx-sender)
      (certificate-id (increment-certificate-nonce))
      (producer-data (unwrap! (map-get? producers caller) err-not-found))
      (current-cert-count (get total-certificates producer-data))
    )
    ;; Validate producer is registered and active
    (asserts! (get active producer-data) err-unauthorized)
    ;; Validate energy type
    (asserts! (is-valid-energy-type energy-type) err-invalid-energy-type)
    ;; Validate energy amount
    (asserts! (> energy-amount-mwh u0) err-zero-amount)
    ;; Validate generation period
    (asserts! (< generation-start generation-end) err-invalid-input)
    (asserts! (<= generation-end stacks-block-height) err-invalid-input)
    
    ;; Create certificate
    (map-set certificates certificate-id {
      certificate-id: certificate-id,
      producer: caller,
      owner: caller,
      energy-type: energy-type,
      energy-amount-mwh: energy-amount-mwh,
      generation-start: generation-start,
      generation-end: generation-end,
      issued-at: stacks-block-height,
      verified-at: none,
      verified-by: none,
      status: status-pending,
      retired: false,
      retired-at: none,
      retired-by: none,
      metadata-uri: metadata-uri
    })
    
    ;; Add to producer's certificate index
    (map-set producer-certificates 
      { producer: caller, index: current-cert-count }
      certificate-id
    )
    
    ;; Update producer's total certificate count
    (map-set producers caller
      (merge producer-data { total-certificates: (+ current-cert-count u1) })
    )
    
    ;; Initialize transfer count
    (map-set certificate-transfer-count certificate-id u0)
    
    (ok certificate-id)
  )
)

;; Verify a certificate (only certification authorities)
(define-public (verify-certificate (certificate-id uint))
  (let
    (
      (caller tx-sender)
      (cert (unwrap! (map-get? certificates certificate-id) err-not-found))
      (authority-data (unwrap! (map-get? certification-authorities caller) err-not-authority))
    )
    ;; Check caller is active authority
    (asserts! (get active authority-data) err-not-authority)
    ;; Check certificate is pending
    (asserts! (is-eq (get status cert) status-pending) err-invalid-input)
    ;; Check certificate is not retired
    (asserts! (not (get retired cert)) err-already-retired)
    
    ;; Update certificate status
    (map-set certificates certificate-id
      (merge cert {
        status: status-verified,
        verified-at: (some stacks-block-height),
        verified-by: (some caller)
      })
    )
    
    ;; Update authority's verification count
    (map-set certification-authorities caller
      (merge authority-data { 
        certificates-verified: (+ (get certificates-verified authority-data) u1) 
      })
    )
    
    (ok true)
  )
)

;; Transfer certificate ownership
(define-public (transfer-certificate
  (certificate-id uint)
  (new-owner principal)
)
  (let
    (
      (caller tx-sender)
      (cert (unwrap! (map-get? certificates certificate-id) err-not-found))
      (current-transfer-count (default-to u0 (map-get? certificate-transfer-count certificate-id)))
    )
    ;; Check caller is current owner
    (asserts! (is-eq caller (get owner cert)) err-not-owner)
    ;; Check certificate is verified
    (asserts! (is-eq (get status cert) status-verified) err-not-verified)
    ;; Check certificate is not retired
    (asserts! (not (get retired cert)) err-already-retired)
    ;; Check new owner is different
    (asserts! (not (is-eq caller new-owner)) err-invalid-input)
    
    ;; Update certificate ownership
    (map-set certificates certificate-id
      (merge cert {
        owner: new-owner,
        status: status-transferred
      })
    )
    
    ;; Record transfer history
    (map-set certificate-transfers
      { certificate-id: certificate-id, transfer-index: current-transfer-count }
      {
        from: caller,
        to: new-owner,
        transferred-at: stacks-block-height
      }
    )
    
    ;; Update transfer count
    (map-set certificate-transfer-count certificate-id (+ current-transfer-count u1))
    
    (ok true)
  )
)

;; Retire a certificate (consume it)
(define-public (retire-certificate (certificate-id uint))
  (let
    (
      (caller tx-sender)
      (cert (unwrap! (map-get? certificates certificate-id) err-not-found))
    )
    ;; Check caller is current owner
    (asserts! (is-eq caller (get owner cert)) err-not-owner)
    ;; Check certificate is verified
    (asserts! (is-eq (get status cert) status-verified) err-not-verified)
    ;; Check certificate is not already retired
    (asserts! (not (get retired cert)) err-already-retired)
    
    ;; Retire certificate
    (map-set certificates certificate-id
      (merge cert {
        status: status-retired,
        retired: true,
        retired-at: (some stacks-block-height),
        retired-by: (some caller)
      })
    )
    
    (ok true)
  )
)

;; Revoke certification authority (only contract owner)
(define-public (revoke-authority (authority principal))
  (let
    (
      (authority-data (unwrap! (map-get? certification-authorities authority) err-not-found))
    )
    ;; Only contract owner can revoke
    (asserts! (is-contract-owner) err-owner-only)
    
    ;; Deactivate authority
    (ok (map-set certification-authorities authority
      (merge authority-data { active: false })
    ))
  )
)

;; Read-Only Functions

;; Get producer details
(define-read-only (get-producer (producer principal))
  (ok (map-get? producers producer))
)

;; Get certificate details
(define-read-only (get-certificate (certificate-id uint))
  (ok (map-get? certificates certificate-id))
)

;; Get certification authority status
(define-read-only (get-authority-status (authority principal))
  (ok (map-get? certification-authorities authority))
)

;; Check if certificate is valid (verified and not retired)
(define-read-only (is-certificate-valid (certificate-id uint))
  (match (map-get? certificates certificate-id)
    cert (ok (and 
      (is-eq (get status cert) status-verified)
      (not (get retired cert))
    ))
    err-not-found
  )
)

;; Get total certificates issued by a producer
(define-read-only (get-producer-certificate-count (producer principal))
  (match (map-get? producers producer)
    producer-data (ok (get total-certificates producer-data))
    err-not-found
  )
)

;; Get certificate by producer index
(define-read-only (get-certificate-by-index (producer principal) (index uint))
  (ok (map-get? producer-certificates { producer: producer, index: index }))
)

;; Get certificate transfer count
(define-read-only (get-certificate-transfer-count (certificate-id uint))
  (ok (map-get? certificate-transfer-count certificate-id))
)

;; Get transfer details
(define-read-only (get-transfer-details (certificate-id uint) (transfer-index uint))
  (ok (map-get? certificate-transfers { certificate-id: certificate-id, transfer-index: transfer-index }))
)

;; Get current certificate nonce
(define-read-only (get-certificate-nonce)
  (ok (var-get certificate-nonce))
)

;; Get current producer nonce
(define-read-only (get-producer-nonce)
  (ok (var-get producer-nonce))
)

;; Check if address is contract owner
(define-read-only (is-owner (address principal))
  (ok (is-eq address contract-owner))
)

;; Check if address is active authority
(define-read-only (is-active-authority (address principal))
  (ok (is-certification-authority address))
)

;; Get certificate owner
(define-read-only (get-certificate-owner (certificate-id uint))
  (match (map-get? certificates certificate-id)
    cert (ok (some (get owner cert)))
    (ok none)
  )
)

;; Get certificate status
(define-read-only (get-certificate-status (certificate-id uint))
  (match (map-get? certificates certificate-id)
    cert (ok (some (get status cert)))
    (ok none)
  )
)

;; title: green-proof-certification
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

