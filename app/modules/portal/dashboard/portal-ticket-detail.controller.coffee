###
# Copyright (c) 2026-present EdgeServers
###

class PortalTicketDetailController
    @.$inject = [
        "$tgHttp"
        "$q"
        "$tgConfig"
        "$tgLocation"
        "$routeParams"
    ]

    constructor: (@http, @q, @config, @location, @routeParams) ->
        @apiUrl = (@config.get("api") or "/api/v1/").replace(/\/$/, "")
        @orgSlug = @routeParams.orgSlug
        @ticketId = @routeParams.id
        @ticket = null
        @comments = []
        @reply = body: ""
        @submitting = false
        @loading = true
        @error = null
        @.load()

    load: () ->
        @q.all([
            @http.get("#{@apiUrl}/helpdesk/tickets/#{@ticketId}")
            @http.get("#{@apiUrl}/helpdesk/comments?ticket=#{@ticketId}")
        ]).then ([tk, cm]) =>
            @ticket = tk.data
            @comments = cm.data or []
            @loading = false
        , (err) =>
            @loading = false
            if err?.status == 403 or err?.status == 404
                @error = "We couldn't find that ticket. It might belong to a different account."
            else
                @error = err?.data or "Could not load ticket."

    submitReply: () ->
        return if @submitting
        return unless @reply.body and @reply.body.trim()
        @submitting = true
        payload =
            ticket: @ticket.id
            body: @reply.body.trim()
            is_internal_note: false
        @http.post("#{@apiUrl}/helpdesk/comments", payload).then (resp) =>
            @comments.push(resp.data)
            @reply.body = ""
            @submitting = false
        , (err) =>
            @submitting = false
            @error = err?.data or "Reply failed"

    back: () ->
        @location.path("/portal/#{@orgSlug}/tickets")


angular.module("taigaPortal").controller(
    "PortalTicketDetail", PortalTicketDetailController
)
