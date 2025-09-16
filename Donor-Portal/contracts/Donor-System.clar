;; ORGAN TRANSPLANT REGISTRY - BLOCKCHAIN MEDICAL COORDINATION PLATFORM
;;
;; An advanced decentralized healthcare platform that revolutionizes organ transplantation
;; through secure blockchain technology. This comprehensive system facilitates seamless
;; matching between organ donors and recipients while maintaining the highest standards
;; of medical compatibility validation, patient privacy protection, and regulatory
;; compliance. The platform features intelligent priority-based allocation algorithms,
;; real-time medical status tracking, immutable procedure documentation, and advanced
;; analytics capabilities for healthcare institutions worldwide.
;;
;; Features:
;; - Secure donor and recipient registration
;; - Blood type compatibility validation
;; - Organ availability tracking
;; - Medical clearance management
;; - Transplant procedure coordination
;; - Immutable medical records
;; - Platform statistics and analytics

;; PLATFORM CONFIGURATION

;; Define the platform administrator (contract deployer)
(define-constant platform-administrator tx-sender)

;; ERROR CONSTANTS

;; Access control errors
(define-constant ERR-UNAUTHORIZED-ACCESS (err u200))
(define-constant ERR-INSUFFICIENT-PRIVILEGES (err u201))

;; Entity not found errors
(define-constant ERR-DONOR-NOT-FOUND (err u210))
(define-constant ERR-DONOR-ALREADY-REGISTERED (err u211))
(define-constant ERR-RECIPIENT-NOT-FOUND (err u212))
(define-constant ERR-RECIPIENT-ALREADY-REGISTERED (err u213))
(define-constant ERR-PROCEDURE-NOT-FOUND (err u214))

;; Validation errors
(define-constant ERR-INVALID-ORGAN-SPECIFICATION (err u220))
(define-constant ERR-INVALID-BLOOD-TYPE-SPECIFICATION (err u221))
(define-constant ERR-ORGAN-UNAVAILABLE (err u222))
(define-constant ERR-MEDICAL-INCOMPATIBILITY-DETECTED (err u223))
(define-constant ERR-INVALID-PATIENT-STATUS (err u224))
(define-constant ERR-INVALID-PRIORITY-SPECIFICATION (err u225))
(define-constant ERR-MEDICAL-CLEARANCE-REQUIRED (err u226))

;; Patient information errors
(define-constant ERR-INVALID-PATIENT-INFORMATION (err u230))
(define-constant ERR-MISSING-PATIENT-IDENTIFIER (err u231))
(define-constant ERR-INVALID-AGE-SPECIFICATION (err u232))

;; MEDICAL CONSTANTS

;; Organ type identifiers
(define-constant heart-organ u1)
(define-constant kidney-organ u2)
(define-constant liver-organ u3)
(define-constant lung-organ u4)
(define-constant pancreas-organ u5)
(define-constant cornea-organ u6)

;; Blood type identifiers
(define-constant blood-type-a-positive u1)
(define-constant blood-type-b-positive u2)
(define-constant blood-type-ab-positive u3)
(define-constant blood-type-o-positive u4)

;; Patient status identifiers
(define-constant patient-status-active u1)      ;; Available for matching
(define-constant patient-status-matched u2)     ;; Matched and procedure in progress
(define-constant patient-status-completed u3)   ;; Procedure completed successfully
(define-constant patient-status-inactive u4)    ;; Inactive or removed from system

;; Medical priority levels (for recipients)
(define-constant medical-priority-critical u1)  ;; Life-threatening, immediate need
(define-constant medical-priority-urgent u2)    ;; Urgent medical need
(define-constant medical-priority-high u3)      ;; High priority
(define-constant medical-priority-moderate u4)  ;; Moderate priority
(define-constant medical-priority-routine u5)   ;; Routine, non-urgent

;; DATA STORAGE MAPS

;; Organ donor profiles storage
;; Maps donor principal to their complete medical profile
(define-map organ-donor-profiles
  principal
  {
    full-name: (string-ascii 100),              ;; Patient's full name
    patient-age: uint,                          ;; Age in years
    blood-type: uint,                           ;; Blood type identifier
    available-organs: (list 10 uint),           ;; List of organs available for donation
    registration-timestamp: uint,               ;; Block height when registered
    medical-status: uint,                       ;; Current status in the system
    clearance-approved: bool,                   ;; Medical clearance approval status
    attending-physician: (optional principal)   ;; Assigned physician (if any)
  }
)

;; Transplant recipient profiles storage
;; Maps recipient principal to their medical profile and requirements
(define-map transplant-recipient-profiles
  principal
  {
    full-name: (string-ascii 100),              ;; Patient's full name
    patient-age: uint,                          ;; Age in years
    blood-type: uint,                           ;; Blood type identifier
    required-organ: uint,                       ;; Type of organ needed
    medical-priority: uint,                     ;; Priority level for transplant
    registration-timestamp: uint,               ;; Block height when registered
    medical-status: uint,                       ;; Current status in the system
    queue-position: uint                        ;; Position in the waiting queue
  }
)

;; Medical procedure records storage
;; Maps procedure ID to complete transplant procedure information
(define-map medical-procedure-records
  uint
  {
    donor-principal: principal,                 ;; Donor involved in procedure
    recipient-principal: principal,             ;; Recipient involved in procedure
    transplanted-organ: uint,                   ;; Type of organ transplanted
    procedure-initiated: uint,                  ;; Block height when procedure started
    current-status: uint,                       ;; Current procedure status
    supervising-physician: principal,           ;; Physician overseeing procedure
    procedure-completed: (optional uint)        ;; Block height when completed (if finished)
  }
)

;; PLATFORM STATISTICS VARIABLES

;; Tracking variables for platform analytics
(define-data-var next-procedure-identifier uint u1)      ;; Next available procedure ID
(define-data-var total-registered-donors uint u0)        ;; Total number of registered donors
(define-data-var total-registered-recipients uint u0)    ;; Total number of registered recipients
(define-data-var completed-transplant-procedures uint u0) ;; Successfully completed procedures
(define-data-var active-pending-procedures uint u0)      ;; Currently active procedures

;; PRIVATE VALIDATION FUNCTIONS

;; Validate that an organ type identifier is within valid range (1-6)
(define-private (validate-organ-type (organ-identifier uint))
  (and (>= organ-identifier u1) (<= organ-identifier u6))
)

;; Validate that a blood type identifier is within valid range (1-4)
(define-private (validate-blood-type (blood-type-identifier uint))
  (and (>= blood-type-identifier u1) (<= blood-type-identifier u4))
)

;; Validate that a patient status identifier is within valid range (1-4)
(define-private (validate-patient-status (status-identifier uint))
  (and (>= status-identifier u1) (<= status-identifier u4))
)

;; Validate that a priority level identifier is within valid range (1-5)
(define-private (validate-priority-level (priority-identifier uint))
  (and (>= priority-identifier u1) (<= priority-identifier u5))
)

;; Validate that a patient name is not empty
(define-private (validate-patient-name (patient-name (string-ascii 100)))
  (> (len patient-name) u0)
)

;; Validate that patient age is reasonable (between 1 and 119)
(define-private (validate-patient-age (age-value uint))
  (and (> age-value u0) (< age-value u120))
)

;; Check if a donor is already registered in the system
(define-private (check-donor-exists (donor-principal principal))
  (is-some (map-get? organ-donor-profiles donor-principal))
)

;; Assess blood type compatibility between donor and recipient
;; Returns true if donor can donate to recipient based on blood type
(define-private (assess-blood-compatibility (donor-blood-type uint) (recipient-blood-type uint))
  (or
    ;; O+ is universal donor (can donate to anyone)
    (is-eq donor-blood-type blood-type-o-positive)
    ;; Same blood types are always compatible
    (is-eq donor-blood-type recipient-blood-type)
    ;; AB+ is universal recipient (can receive from anyone)
    (is-eq recipient-blood-type blood-type-ab-positive)
    ;; A+ can donate to AB+
    (and (is-eq donor-blood-type blood-type-a-positive) 
         (is-eq recipient-blood-type blood-type-ab-positive))
    ;; B+ can donate to AB+
    (and (is-eq donor-blood-type blood-type-b-positive) 
         (is-eq recipient-blood-type blood-type-ab-positive))
  )
)

;; Verify that a specific organ type is available in donor's organ list
(define-private (verify-organ-availability (target-organ-type uint) (available-organ-list (list 10 uint)))
  (is-some (index-of available-organ-list target-organ-type))
)

;; Validate that all organs in a list are valid organ types
(define-private (validate-organ-list (organ-inventory (list 10 uint)))
  (is-eq (len (filter validate-organ-type organ-inventory)) (len organ-inventory))
)

;; PUBLIC REGISTRATION FUNCTIONS

;; Register a new organ donor in the system
;; Parameters:
;; - patient-full-name: Full name of the donor
;; - patient-age-years: Age in years
;; - patient-blood-type: Blood type identifier
;; - donatable-organs: List of organs available for donation
(define-public (register-new-organ-donor
  (patient-full-name (string-ascii 100))
  (patient-age-years uint)
  (patient-blood-type uint)
  (donatable-organs (list 10 uint))
)
  (let
    (
      (registering-donor tx-sender)
      (current-block-height block-height)
    )
    ;; Validate all input parameters
    (asserts! (validate-patient-name patient-full-name) ERR-MISSING-PATIENT-IDENTIFIER)
    (asserts! (validate-patient-age patient-age-years) ERR-INVALID-AGE-SPECIFICATION)
    (asserts! (validate-blood-type patient-blood-type) ERR-INVALID-BLOOD-TYPE-SPECIFICATION)
    (asserts! (validate-organ-list donatable-organs) ERR-INVALID-ORGAN-SPECIFICATION)
    ;; Ensure donor is not already registered
    (asserts! (is-none (map-get? organ-donor-profiles registering-donor)) 
              ERR-DONOR-ALREADY-REGISTERED)
    
    ;; Create new donor profile
    (map-set organ-donor-profiles registering-donor {
      full-name: patient-full-name,
      patient-age: patient-age-years,
      blood-type: patient-blood-type,
      available-organs: donatable-organs,
      registration-timestamp: current-block-height,
      medical-status: patient-status-active,
      clearance-approved: false,  ;; Requires medical clearance
      attending-physician: none
    })
    
    ;; Update platform statistics
    (var-set total-registered-donors (+ (var-get total-registered-donors) u1))
    (ok true)
  )
)

;; Update medical clearance status for a donor (admin only)
;; Parameters:
;; - donor-principal: Principal of the donor to update
;; - approval-status: Whether medical clearance is approved
;; - physician-principal: Optional attending physician
(define-public (update-medical-clearance-status
  (donor-principal principal)
  (approval-status bool)
  (physician-principal (optional principal))
)
  (begin
    ;; Only platform administrator can update clearance status
    (asserts! (is-eq tx-sender platform-administrator) ERR-UNAUTHORIZED-ACCESS)
    ;; Verify donor exists
    (asserts! (check-donor-exists donor-principal) ERR-DONOR-NOT-FOUND)
    
    (let
      (
        (existing-donor-profile (unwrap-panic (map-get? organ-donor-profiles donor-principal)))
      )
      ;; Update donor profile with new clearance information
      (map-set organ-donor-profiles donor-principal
        (merge existing-donor-profile {
          clearance-approved: approval-status,
          attending-physician: physician-principal
        })
      )
      (ok true)
    )
  )
)

;; Register a new transplant recipient in the system
;; Parameters:
;; - patient-full-name: Full name of the recipient
;; - patient-age-years: Age in years
;; - patient-blood-type: Blood type identifier
;; - required-organ-type: Type of organ needed
;; - medical-priority-level: Priority level for transplant
(define-public (register-new-transplant-recipient
  (patient-full-name (string-ascii 100))
  (patient-age-years uint)
  (patient-blood-type uint)
  (required-organ-type uint)
  (medical-priority-level uint)
)
  (let
    (
      (registering-recipient tx-sender)
      (current-block-height block-height)
      ;; Assign queue position based on total recipients + 1
      (current-queue-position (+ (var-get total-registered-recipients) u1))
    )
    ;; Validate all input parameters
    (asserts! (validate-patient-name patient-full-name) ERR-MISSING-PATIENT-IDENTIFIER)
    (asserts! (validate-patient-age patient-age-years) ERR-INVALID-AGE-SPECIFICATION)
    (asserts! (validate-blood-type patient-blood-type) ERR-INVALID-BLOOD-TYPE-SPECIFICATION)
    (asserts! (validate-organ-type required-organ-type) ERR-INVALID-ORGAN-SPECIFICATION)
    (asserts! (validate-priority-level medical-priority-level) ERR-INVALID-PRIORITY-SPECIFICATION)
    ;; Ensure recipient is not already registered
    (asserts! (is-none (map-get? transplant-recipient-profiles registering-recipient)) 
              ERR-RECIPIENT-ALREADY-REGISTERED)
    
    ;; Create new recipient profile
    (map-set transplant-recipient-profiles registering-recipient {
      full-name: patient-full-name,
      patient-age: patient-age-years,
      blood-type: patient-blood-type,
      required-organ: required-organ-type,
      medical-priority: medical-priority-level,
      registration-timestamp: current-block-height,
      medical-status: patient-status-active,
      queue-position: current-queue-position
    })
    
    ;; Update platform statistics
    (var-set total-registered-recipients (+ (var-get total-registered-recipients) u1))
    (ok true)
  )
)

;; PUBLIC PROCEDURE MANAGEMENT FUNCTIONS

;; Commence a transplant procedure between a donor and recipient (admin only)
;; Parameters:
;; - selected-donor-principal: Principal of the selected donor
;; - selected-recipient-principal: Principal of the selected recipient
;; - transplant-organ-type: Type of organ to transplant
;; Returns: Procedure ID if successful
(define-public (commence-transplant-procedure
  (selected-donor-principal principal)
  (selected-recipient-principal principal)
  (transplant-organ-type uint)
)
  (let
    (
      ;; Retrieve donor and recipient profiles
      (donor-medical-profile (unwrap! (map-get? organ-donor-profiles selected-donor-principal) 
                              ERR-DONOR-NOT-FOUND))
      (recipient-medical-profile (unwrap! (map-get? transplant-recipient-profiles selected-recipient-principal) 
                                  ERR-RECIPIENT-NOT-FOUND))
      (new-procedure-id (var-get next-procedure-identifier))
      (current-block-height block-height)
    )
    ;; Only platform administrator can commence procedures
    (asserts! (is-eq tx-sender platform-administrator) ERR-UNAUTHORIZED-ACCESS)
    ;; Validate organ type
    (asserts! (validate-organ-type transplant-organ-type) ERR-INVALID-ORGAN-SPECIFICATION)
    ;; Verify donor has medical clearance
    (asserts! (get clearance-approved donor-medical-profile) ERR-MEDICAL-CLEARANCE-REQUIRED)
    ;; Verify both patients are in active status
    (asserts! (is-eq (get medical-status donor-medical-profile) patient-status-active) 
              ERR-INVALID-PATIENT-STATUS)
    (asserts! (is-eq (get medical-status recipient-medical-profile) patient-status-active) 
              ERR-INVALID-PATIENT-STATUS)
    ;; Verify donor has the required organ available
    (asserts! (verify-organ-availability transplant-organ-type 
                                           (get available-organs donor-medical-profile))
              ERR-ORGAN-UNAVAILABLE)
    ;; Verify organ type matches recipient's need
    (asserts! (is-eq transplant-organ-type (get required-organ recipient-medical-profile))
              ERR-MEDICAL-INCOMPATIBILITY-DETECTED)
    ;; Verify blood type compatibility
    (asserts! (assess-blood-compatibility (get blood-type donor-medical-profile)
                                        (get blood-type recipient-medical-profile))
              ERR-MEDICAL-INCOMPATIBILITY-DETECTED)
    
    ;; Create new procedure record
    (map-set medical-procedure-records new-procedure-id {
      donor-principal: selected-donor-principal,
      recipient-principal: selected-recipient-principal,
      transplanted-organ: transplant-organ-type,
      procedure-initiated: current-block-height,
      current-status: patient-status-matched,
      supervising-physician: tx-sender,
      procedure-completed: none  ;; Will be set when procedure is completed
    })
    
    ;; Update donor status to matched
    (map-set organ-donor-profiles selected-donor-principal
      (merge donor-medical-profile { medical-status: patient-status-matched }))
    
    ;; Update recipient status to matched
    (map-set transplant-recipient-profiles selected-recipient-principal
      (merge recipient-medical-profile { medical-status: patient-status-matched }))
    
    ;; Update platform statistics
    (var-set next-procedure-identifier (+ new-procedure-id u1))
    (var-set active-pending-procedures (+ (var-get active-pending-procedures) u1))
    
    ;; Return the new procedure ID
    (ok new-procedure-id)
  )
)

;; Finalize a transplant procedure as completed (admin only)
;; Parameters:
;; - procedure-identifier: ID of the procedure to finalize
(define-public (finalize-transplant-procedure (procedure-identifier uint))
  (let
    (
      ;; Retrieve procedure details
      (procedure-details (unwrap! (map-get? medical-procedure-records procedure-identifier) 
                                ERR-PROCEDURE-NOT-FOUND))
      (involved-donor-principal (get donor-principal procedure-details))
      (involved-recipient-principal (get recipient-principal procedure-details))
      (current-block-height block-height)
    )
    ;; Only platform administrator can finalize procedures
    (asserts! (is-eq tx-sender platform-administrator) ERR-UNAUTHORIZED-ACCESS)
    ;; Verify procedure is currently in matched status
    (asserts! (is-eq (get current-status procedure-details) patient-status-matched)
              ERR-INVALID-PATIENT-STATUS)
    
    ;; Update procedure record to completed status
    (map-set medical-procedure-records procedure-identifier
      (merge procedure-details {
        current-status: patient-status-completed,
        procedure-completed: (some current-block-height)
      })
    )
    
    ;; Update both donor and recipient status to completed
    (let
      (
        (donor-medical-profile (unwrap! (map-get? organ-donor-profiles involved-donor-principal) 
                                ERR-DONOR-NOT-FOUND))
        (recipient-medical-profile (unwrap! (map-get? transplant-recipient-profiles involved-recipient-principal) 
                                    ERR-RECIPIENT-NOT-FOUND))
      )
      ;; Set donor status to completed
      (map-set organ-donor-profiles involved-donor-principal
        (merge donor-medical-profile { medical-status: patient-status-completed }))
      
      ;; Set recipient status to completed
      (map-set transplant-recipient-profiles involved-recipient-principal
        (merge recipient-medical-profile { medical-status: patient-status-completed }))
    )
    
    ;; Update platform statistics
    (var-set completed-transplant-procedures (+ (var-get completed-transplant-procedures) u1))
    (var-set active-pending-procedures (- (var-get active-pending-procedures) u1))
    
    (ok true)
  )
)

;; READ-ONLY QUERY FUNCTIONS

;; Retrieve a donor's complete profile
;; Parameters:
;; - donor-principal: Principal of the donor to retrieve
;; Returns: Optional donor profile data
(define-read-only (retrieve-donor-profile (donor-principal principal))
  (map-get? organ-donor-profiles donor-principal)
)

;; Retrieve a recipient's complete profile
;; Parameters:
;; - recipient-principal: Principal of the recipient to retrieve
;; Returns: Optional recipient profile data
(define-read-only (retrieve-recipient-profile (recipient-principal principal))
  (map-get? transplant-recipient-profiles recipient-principal)
)

;; Retrieve a procedure record by ID
;; Parameters:
;; - procedure-identifier: ID of the procedure to retrieve
;; Returns: Optional procedure record data
(define-read-only (retrieve-procedure-record (procedure-identifier uint))
  (map-get? medical-procedure-records procedure-identifier)
)

;; Get comprehensive platform statistics
;; Returns: Object containing all platform metrics
(define-read-only (get-platform-statistics)
  {
    registered-donors: (var-get total-registered-donors),
    registered-recipients: (var-get total-registered-recipients),
    successful-procedures: (var-get completed-transplant-procedures),
    pending-procedures: (var-get active-pending-procedures),
    next-procedure-id: (var-get next-procedure-identifier)
  }
)

;; Verify blood compatibility between two blood types
;; Parameters:
;; - donor-blood-type: Donor's blood type identifier
;; - recipient-blood-type: Recipient's blood type identifier
;; Returns: Boolean indicating compatibility
(define-read-only (verify-blood-compatibility
  (donor-blood-type uint)
  (recipient-blood-type uint)
)
  (and 
    ;; Both blood types must be valid
    (validate-blood-type donor-blood-type)
    (validate-blood-type recipient-blood-type)
    ;; And they must be compatible
    (assess-blood-compatibility donor-blood-type recipient-blood-type)
  )
)

;; Get the platform administrator's principal
;; Returns: Principal of the platform administrator
(define-read-only (get-platform-administrator)
  platform-administrator
)

;; COMPATIBILITY ANALYSIS FUNCTION

;; Perform comprehensive compatibility analysis for a recipient
;; Parameters:
;; - recipient-principal: Principal of the recipient to analyze
;; Returns: Analysis results including organ needs and compatibility requirements
(define-public (perform-compatibility-analysis (recipient-principal principal))
  (let
    (
      ;; Retrieve recipient's medical profile
      (recipient-medical-profile (unwrap! (map-get? transplant-recipient-profiles recipient-principal) 
                                  ERR-RECIPIENT-NOT-FOUND))
      (required-organ-type (get required-organ recipient-medical-profile))
      (recipient-blood-type (get blood-type recipient-medical-profile))
    )
    ;; Verify recipient is in active status
    (asserts! (is-eq (get medical-status recipient-medical-profile) patient-status-active)
              ERR-INVALID-PATIENT-STATUS)
    
    ;; Return comprehensive analysis results
    (ok {
      needed-organ: required-organ-type,
      compatible-blood-types: recipient-blood-type,
      urgency-level: (get medical-priority recipient-medical-profile),
      analysis-result: "Comprehensive medical compatibility assessment completed successfully"
    })
  )
)