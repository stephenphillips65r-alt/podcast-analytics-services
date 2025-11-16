
;; Podcast Analytics Services Platform
;; Measurement system for listener insights, engagement metrics, advertising effectiveness, and growth strategies

(define-constant ERR-NOT-AUTHORIZED (err u101))
(define-constant ERR-PODCAST-NOT-FOUND (err u102))
(define-constant ERR-INVALID-METRIC (err u103))
(define-constant ERR-UNAUTHORIZED-ACCESS (err u104))

(define-data-var podcast-counter uint u0)
(define-data-var campaign-counter uint u0)
(define-data-var contract-owner principal tx-sender)

(define-map podcasts
  { podcast-id: uint }
  {
    title: (string-ascii 128),
    creator: principal,
    total-listeners: uint,
    average-duration: uint,
    episodes: uint
  }
)

(define-map engagement-metrics
  { podcast-id: uint }
  {
    download-count: uint,
    completion-rate: uint,
    skip-rate: uint,
    rewind-actions: uint
  }
)

(define-map advertising-campaigns
  { campaign-id: uint }
  {
    podcast-id: uint,
    advertiser: principal,
    impressions: uint,
    clicks: uint,
    conversions: uint,
    budget: uint,
    status: (string-ascii 32)
  }
)

(define-map listener-segments
  { podcast-id: uint, segment-id: uint }
  {
    segment-name: (string-ascii 64),
    listener-count: uint,
    demographic-category: (string-ascii 32),
    engagement-level: (string-ascii 32)
  }
)

(define-public (register-podcast (title (string-ascii 128)))
  (let ((new-id (+ (var-get podcast-counter) u1)))
    (begin
      (map-set podcasts
        { podcast-id: new-id }
        {
          title: title,
          creator: tx-sender,
          total-listeners: u0,
          average-duration: u0,
          episodes: u0
        }
      )
      (var-set podcast-counter new-id)
      (ok new-id)
    )
  )
)

(define-public (record-listener-metrics (podcast-id uint) (downloads uint) (completion uint) (skips uint))
  (match (map-get? podcasts { podcast-id: podcast-id })
    podcast
    (if (is-eq (get creator podcast) tx-sender)
      (begin
        (map-set engagement-metrics
          { podcast-id: podcast-id }
          {
            download-count: downloads,
            completion-rate: completion,
            skip-rate: skips,
            rewind-actions: u0
          }
        )
        (ok true)
      )
      ERR-NOT-AUTHORIZED
    )
    ERR-PODCAST-NOT-FOUND
  )
)

(define-public (create-advertising-campaign (podcast-id uint) (advertiser principal) (budget uint))
  (match (map-get? podcasts { podcast-id: podcast-id })
    podcast
    (if (is-eq (get creator podcast) tx-sender)
      (let ((new-campaign-id (+ (var-get campaign-counter) u1)))
        (begin
          (map-set advertising-campaigns
            { campaign-id: new-campaign-id }
            {
              podcast-id: podcast-id,
              advertiser: advertiser,
              impressions: u0,
              clicks: u0,
              conversions: u0,
              budget: budget,
              status: "active"
            }
          )
          (var-set campaign-counter new-campaign-id)
          (ok new-campaign-id)
        )
      )
      ERR-NOT-AUTHORIZED
    )
    ERR-PODCAST-NOT-FOUND
  )
)

(define-public (update-campaign-metrics (campaign-id uint) (impressions uint) (clicks uint) (conversions uint))
  (match (map-get? advertising-campaigns { campaign-id: campaign-id })
    campaign
    (let ((podcast-id (get podcast-id campaign)))
      (match (map-get? podcasts { podcast-id: podcast-id })
        podcast
        (if (is-eq (get creator podcast) tx-sender)
          (begin
            (map-set advertising-campaigns
              { campaign-id: campaign-id }
              (merge campaign {
                impressions: impressions,
                clicks: clicks,
                conversions: conversions
              })
            )
            (ok true)
          )
          ERR-NOT-AUTHORIZED
        )
        ERR-PODCAST-NOT-FOUND
      )
    )
    ERR-PODCAST-NOT-FOUND
  )
)

(define-public (add-listener-segment (podcast-id uint) (segment-id uint) (name (string-ascii 64)) (count uint) (category (string-ascii 32)) (engagement (string-ascii 32)))
  (match (map-get? podcasts { podcast-id: podcast-id })
    podcast
    (if (is-eq (get creator podcast) tx-sender)
      (begin
        (map-set listener-segments
          { podcast-id: podcast-id, segment-id: segment-id }
          {
            segment-name: name,
            listener-count: count,
            demographic-category: category,
            engagement-level: engagement
          }
        )
        (ok true)
      )
      ERR-NOT-AUTHORIZED
    )
    ERR-PODCAST-NOT-FOUND
  )
)

(define-read-only (get-podcast-info (podcast-id uint))
  (map-get? podcasts { podcast-id: podcast-id })
)

(define-read-only (get-engagement-data (podcast-id uint))
  (map-get? engagement-metrics { podcast-id: podcast-id })
)

(define-read-only (get-campaign-details (campaign-id uint))
  (map-get? advertising-campaigns { campaign-id: campaign-id })
)

(define-read-only (get-listener-segment (podcast-id uint) (segment-id uint))
  (map-get? listener-segments { podcast-id: podcast-id, segment-id: segment-id })
)

(define-read-only (get-total-podcasts)
  (var-get podcast-counter)
)

(define-read-only (get-total-campaigns)
  (var-get campaign-counter)
)

