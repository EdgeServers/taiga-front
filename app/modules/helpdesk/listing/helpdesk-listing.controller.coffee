###
# Copyright (c) 2026-present EdgeServers
###

class HelpdeskListingController
    @.$inject = [
        "$tgHttp"
        "$q"
        "$tgConfig"
        "$tgLocation"
    ]

    constructor: (@http, @q, @config, @location) ->
        api = @config.get("api") or "/api/v1/"
        @apiUrl = api.replace(/\/$/, "")
        @tickets = []
        @statuses = []
        @queues = []
        @statusBySlug = {}
        @queueBySlug = {}
        @loading = true
        @error = null
        @.load()

    load: () ->
        @q.all([
            @http.get("#{@apiUrl}/helpdesk/tickets")
            @http.get("#{@apiUrl}/helpdesk/statuses")
            @http.get("#{@apiUrl}/helpdesk/queues")
        ]).then ([tk, st, q]) =>
            @tickets = tk.data or []
            @statuses = st.data or []
            @queues = q.data or []
            @statusById = {}
            @queueById = {}
            @statusById[s.id] = s for s in @statuses
            @queueById[q2.id] = q2 for q2 in @queues
            @loading = false
        , (err) =>
            @loading = false
            @error = err?.data or err?.statusText or "load failed"

    statusName: (id) -> @statusById?[id]?.name or "—"
    queueName:  (id) -> @queueById?[id]?.name or "—"

    open: (ticket) ->
        @location.path("/helpdesk/#{ticket.id}")


angular.module("taigaHelpdesk").controller(
    "HelpdeskListing", HelpdeskListingController
)
