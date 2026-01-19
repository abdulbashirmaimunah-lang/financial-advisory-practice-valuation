(define-map advisory-practices
  { practice-id: uint }
  {
    owner: principal,
    practice-name: (string-ascii 100),
    established-year: uint,
    appraisal-status: (string-ascii 20),
    valuation-amount: uint,
    appraisal-date: uint
  }
)

(define-map revenue-analysis
  { practice-id: uint }
  {
    annual-revenue: uint,
    revenue-growth-rate: int,
    recurring-revenue-percentage: uint,
    fee-based-revenue: uint,
    aum: uint
  }
)

(define-map client-retention
  { practice-id: uint }
  {
    total-clients: uint,
    retention-rate: uint,
    average-client-relationship-years: uint,
    high-net-worth-clients: uint,
    churn-rate: uint
  }
)

(define-map growth-assessment
  { practice-id: uint }
  {
    market-expansion-score: uint,
    technology-adoption-score: uint,
    team-strength-score: uint,
    market-positioning-score: uint,
    overall-growth-potential: uint
  }
)

(define-map transaction-support
  { transaction-id: uint }
  {
    practice-id: uint,
    buyer-principal: principal,
    seller-principal: principal,
    purchase-price: uint,
    transaction-status: (string-ascii 20),
    closing-date: uint
  }
)

(define-map valuation-multiples
  { metric-id: uint }
  {
    practice-id: uint,
    revenue-multiple: int,
    ebitda-multiple: int,
    aum-multiple: int,
    calculated-valuation: uint
  }
)

(define-constant APPRAISAL-STATUS-PENDING "pending")
(define-constant APPRAISAL-STATUS-COMPLETE "complete")
(define-constant APPRAISAL-STATUS-REVIEW "review")
(define-constant TRANSACTION-STATUS-PENDING "pending")
(define-constant TRANSACTION-STATUS-CLOSED "closed")
(define-constant TRANSACTION-STATUS-CANCELLED "cancelled")

(define-public (register-advisory-practice
  (practice-id uint)
  (owner principal)
  (practice-name (string-ascii 100))
  (established-year uint)
)
  (begin
    (map-set advisory-practices
      { practice-id: practice-id }
      {
        owner: owner,
        practice-name: practice-name,
        established-year: established-year,
        appraisal-status: APPRAISAL-STATUS-PENDING,
        valuation-amount: u0,
        appraisal-date: u0
      }
    )
    (ok true)
  )
)

(define-public (record-revenue-analysis
  (practice-id uint)
  (annual-revenue uint)
  (revenue-growth-rate int)
  (recurring-revenue-percentage uint)
  (fee-based-revenue uint)
  (aum uint)
)
  (begin
    (map-set revenue-analysis
      { practice-id: practice-id }
      {
        annual-revenue: annual-revenue,
        revenue-growth-rate: revenue-growth-rate,
        recurring-revenue-percentage: recurring-revenue-percentage,
        fee-based-revenue: fee-based-revenue,
        aum: aum
      }
    )
    (ok true)
  )
)

(define-public (record-client-retention
  (practice-id uint)
  (total-clients uint)
  (retention-rate uint)
  (avg-relationship-years uint)
  (high-net-worth-clients uint)
  (churn-rate uint)
)
  (begin
    (map-set client-retention
      { practice-id: practice-id }
      {
        total-clients: total-clients,
        retention-rate: retention-rate,
        average-client-relationship-years: avg-relationship-years,
        high-net-worth-clients: high-net-worth-clients,
        churn-rate: churn-rate
      }
    )
    (ok true)
  )
)

(define-public (assess-growth-potential
  (practice-id uint)
  (market-expansion uint)
  (tech-adoption uint)
  (team-strength uint)
  (market-positioning uint)
)
  (let ((overall-score (/ (+ market-expansion (+ tech-adoption (+ team-strength market-positioning))) u4)))
    (begin
      (map-set growth-assessment
        { practice-id: practice-id }
        {
          market-expansion-score: market-expansion,
          technology-adoption-score: tech-adoption,
          team-strength-score: team-strength,
          market-positioning-score: market-positioning,
          overall-growth-potential: overall-score
        }
      )
      (ok true)
    )
  )
)

(define-public (record-valuation-multiples
  (metric-id uint)
  (practice-id uint)
  (revenue-multiple int)
  (ebitda-multiple int)
  (aum-multiple int)
  (calculated-valuation uint)
)
  (begin
    (map-set valuation-multiples
      { metric-id: metric-id }
      {
        practice-id: practice-id,
        revenue-multiple: revenue-multiple,
        ebitda-multiple: ebitda-multiple,
        aum-multiple: aum-multiple,
        calculated-valuation: calculated-valuation
      }
    )
    (ok true)
  )
)

(define-public (complete-appraisal
  (practice-id uint)
  (final-valuation uint)
)
  (let ((current-practice (map-get? advisory-practices { practice-id: practice-id })))
    (match current-practice
      practice (begin
        (map-set advisory-practices
          { practice-id: practice-id }
          (merge practice {
            appraisal-status: APPRAISAL-STATUS-COMPLETE,
            valuation-amount: final-valuation,
            appraisal-date: u0
          })
        )
        (ok true)
      )
      (err u404)
    )
  )
)

(define-public (create-transaction
  (transaction-id uint)
  (practice-id uint)
  (buyer principal)
  (seller principal)
  (purchase-price uint)
  (closing-date uint)
)
  (begin
    (map-set transaction-support
      { transaction-id: transaction-id }
      {
        practice-id: practice-id,
        buyer-principal: buyer,
        seller-principal: seller,
        purchase-price: purchase-price,
        transaction-status: TRANSACTION-STATUS-PENDING,
        closing-date: closing-date
      }
    )
    (ok true)
  )
)

(define-public (close-transaction (transaction-id uint))
  (let ((current-transaction (map-get? transaction-support { transaction-id: transaction-id })))
    (match current-transaction
      transaction (begin
        (map-set transaction-support
          { transaction-id: transaction-id }
          (merge transaction {
            transaction-status: TRANSACTION-STATUS-CLOSED
          })
        )
        (ok true)
      )
      (err u404)
    )
  )
)

(define-read-only (get-practice (practice-id uint))
  (map-get? advisory-practices { practice-id: practice-id })
)

(define-read-only (get-revenue-analysis (practice-id uint))
  (map-get? revenue-analysis { practice-id: practice-id })
)

(define-read-only (get-client-retention (practice-id uint))
  (map-get? client-retention { practice-id: practice-id })
)

(define-read-only (get-growth-assessment (practice-id uint))
  (map-get? growth-assessment { practice-id: practice-id })
)

(define-read-only (get-valuation-multiples (metric-id uint))
  (map-get? valuation-multiples { metric-id: metric-id })
)

(define-read-only (get-transaction (transaction-id uint))
  (map-get? transaction-support { transaction-id: transaction-id })
)

