###
# Copyright (c) 2026-present EdgeServers
###

class HelpdeskDetailController
    @.$inject = [
        "$tgHttp"
        "$q"
        "$tgConfig"
        "$tgLocation"
        "$routeParams"
    ]

    constructor: (@http, @q, @config, @location, @routeParams) ->
        api = @config.get("api") or "/api/v1/"
        @apiUrl = api.replace(/\/$/, "")
        @ticket = null
        @comments = []
        @statuses = []
        @queues = []
        @statusById = {}
        @queueById = {}
        @loading = true
        @error = null
        @reply = {body: "", is_internal_note: false}
        @id = @routeParams.id
        @.load()

    load: () ->
        @q.all([
            @http.get("#{@apiUrl}/helpdesk/tickets/#{@id}")
            @http.get("#{@apiUrl}/helpdesk/comments?ticket=#{@id}")
            @http.get("#{@apiUrl}/helpdesk/statuses")
            @http.get("#{@apiUrl}/helpdesk/queues")
        ]).then ([tk, cm, st, q]) =>
            @ticket = tk.data
            @comments = cm.data or []
            @statuses = st.data or []
            @queues = q.data or []
            @statusById[s.id] = s for s in @statuses
            @queueById[q2.id] = q2 for q2 in @queues
            @loading = false
        , (err) =>
            @loading = false
            @error = err?.data or err?.statusText or "load failed"

    statusName: (id) -> @statusById?[id]?.name or "—"
    queueName:  (id) -> @queueById?[id]?.name or "—"

    submitReply: () ->
        return unless @reply.body and @reply.body.trim()
        payload =
            ticket: @ticket.id
            body: @reply.body
            is_internal_note: !!@reply.is_internal_note
        @http.post("#{@apiUrl}/helpdesk/comments", payload).then (resp) =>
            @comments.push(resp.data)
            @reply = {body: "", is_internal_note: false}
        .catch (err) =>
            @error = err?.data or err?.statusText or "post failed"

    changeStatus: (statusId) ->
        return unless @ticket
        @http.patch("#{@apiUrl}/helpdesk/tickets/#{@ticket.id}", {status: statusId}).then (resp) =>
            @ticket = resp.data
        .catch (err) =>
            @error = err?.data or err?.statusText or "status change failed"

    back: () -> @location.path("/helpdesk")


angular.module("taigaHelpdesk").controller(
    "HelpdeskDetail", HelpdeskDetailController
)
