#lang racket/base

;; Legacy RVT1 compatibility adapter. Production Glaze loads domain.rkt
;; directly; all business logic and runtime management live there.
(require rivet/backend
         racket/match
         "domain.rkt"
         (only-in "core/paths.rkt" ensure-data-dir!)
         (only-in "schema.rkt" UpdateCheck UpdateState))

(provide start start/ports
         start-direct! direct-call app-version)

(define-state version : String app-version)
(define-event notify : String)
(define-event job-progress : (List String))
(define-event episodes-changed : String)
(define-event open-url : String)
(define-event update-available : String)

(define (legacy-event payload)
  (match payload
    [(list "notify" data) (notify data)]
    [(list "job-progress" data) (job-progress data)]
    [(list "episodes-changed" data) (episodes-changed data)]
    [(list "open-url" data) (open-url data)]
    [(list "update-available" data) (update-available data)]
    [_ (void)]))

(define-rpc (health : String)
  (domain:health))

(define-rpc (feed-add [url String] : String)
  (domain:feed-add url))

(define-rpc (feed-remove [id String] : Bool)
  (domain:feed-remove id))

(define-rpc (feed-list : (List (List String)))
  (domain:feed-list))

(define-rpc (feed-refresh [id String] : Int64)
  (domain:feed-refresh id))

(define-rpc (feed-refresh-all : Int64)
  (domain:feed-refresh-all))

(define-rpc (catalog-list : (List (List String)))
  (domain:catalog-list))

(define-rpc (catalog-search [query String] : (List (List String)))
  (domain:catalog-search query))

(define-rpc (feed-peek [url String] : (List (List String)))
  (domain:feed-peek url))

(define-rpc (preview-audio [enclosure-url String] : String)
  (domain:preview-audio enclosure-url))

(define-rpc (episode-list [feed-id String] : (List (List String)))
  (domain:episode-list feed-id))

(define-rpc (episode-recent : (List (List String)))
  (domain:episode-recent))

(define-rpc (episode-download [id String] : String)
  (domain:episode-download id))

(define-rpc (episode-transcribe [id String] : String)
  (domain:episode-transcribe id))

(define-rpc (episode-translate [id String] : String)
  (domain:episode-translate id))

(define-rpc (episode-summarize [id String] : String)
  (domain:episode-summarize id))

(define-rpc (episode-remove-audio [id String] : Bool)
  (domain:episode-remove-audio id))

(define-rpc (episode-pipeline [id String] : String)
  (domain:episode-pipeline id))

(define-rpc (episode-estimate [id String] : String)
  (domain:episode-estimate id))

(define-rpc (episode-set-done [id String] [done String] : Bool)
  (domain:episode-set-done id done))

(define-rpc (resume-last : (List String))
  (domain:resume-last))

(define-rpc (episode-chapters [id String] : (List (List String)))
  (domain:episode-chapters id))

(define-rpc (episode-transcript [id String] : (List (List String)))
  (domain:episode-transcript id))

(define-rpc (episode-summary [id String] : String)
  (domain:episode-summary id))

(define-rpc (position-save [id String] [seconds String] [done String] : Bool)
  (domain:position-save id seconds done))

(define-rpc (job-status [job-id String] : String)
  (domain:job-status job-id))

(define-rpc (job-cancel [job-id String] : Bool)
  (domain:job-cancel job-id))

(define-rpc (settings-list : (List (List String)))
  (domain:settings-list))

(define-rpc (security-status : String)
  (domain:security-status))

(define-rpc (ai-test : String)
  (domain:ai-test))

(define-rpc (settings-set [key String] [value String] : Bool)
  (domain:settings-set key value))

(define-rpc (update-check : UpdateCheck)
  (apply UpdateCheck (domain:update-check)))

(define-rpc (start-download : Void)
  (domain:start-download))

(define-rpc (update-state : UpdateState)
  (apply UpdateState (domain:update-state)))

(define-rpc (open-releases : Void)
  (domain:open-releases))

(define (start in-fd out-fd)
  (parameterize ([current-event-sink legacy-event])
    (init-runtime!)
    (state-set! version app-version)
    (serve-fds in-fd out-fd)))

(define (start/ports in-port out-port)
  (parameterize ([current-event-sink legacy-event])
    (init-runtime!)
    (state-set! version app-version)
    (serve in-port out-port)))
