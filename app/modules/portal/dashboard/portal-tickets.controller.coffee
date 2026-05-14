###
# Copyright (c) 2026-present EdgeServers
###

class PortalTicketsController
    @.$inject = [
        "$tgHttp"
        "$q"
        "$tgConfig"
        "$tgLocation"
        "$routeParams"
        "$tgAuth"
    ]

    constructor: (@http, @q, @config, @location, @routeParams, @auth) ->
        @apiUrl = (@config.get("api") or "/api/v1/").replace(/\/$/, "")
        @orgSlug = @routeParams.orgSlug
        @tickets = []
        @statuses = []
        @statusById = {}
        @loading = true
        @error = null
        @.load()

    load: () ->
        # The customer's JWT pins the org_id, so /api/v1/helpdesk/tickets
        # already returns only THEIR tickets in THEIR org via the row-
        # level filter in TicketViewSet.get_queryset (Phase J3).
        @q.all([
            @http.get("#{@apiUrl}/helpdesk/tickets")
            @http.get("#{@apiUrl}/helpdesk/statuses")
        ]).then ([tk, st]) =>
            @tickets = tk.data or []
            @statuses = st.data or []
            @statusById[s.id] = s for s in @statuses
            @loading = false
        , (err) =>
            @loading = false
            @error = err?.data or err?.statusText or "load failed"

    statusName: (id) -> @statusById?[id]?.name or "—"

    open: (ticket) ->
        @location.path("/portal/#{@orgSlug}/tickets/#{ticket.id}")

    goSubmit: () ->
        @location.path("/portal/#{@orgSlug}/submit")

    logout: () ->
        @auth.logout()
        @location.path("/portal/#{@orgSlug}")


angular.module("taigaPortal").controller(
    "PortalTickets", PortalTicketsController
)
