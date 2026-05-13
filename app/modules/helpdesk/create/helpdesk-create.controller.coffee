###
# Copyright (c) 2026-present EdgeServers
###

class HelpdeskCreateController
    @.$inject = [
        "$tgHttp"
        "$tgConfig"
        "$tgLocation"
    ]

    constructor: (@http, @config, @location) ->
        api = @config.get("api") or "/api/v1/"
        @apiUrl = api.replace(/\/$/, "")
        @queues = []
        @loading = true
        @submitting = false
        @error = null
        @form =
            subject: ""
            body: ""
            priority: "normal"
            queue: null
            requester_email: ""
            requester_name: ""
        @.load()

    load: () ->
        @http.get("#{@apiUrl}/helpdesk/queues").then (resp) =>
            @queues = resp.data or []
            @form.queue = @queues[0]?.id or null
            @loading = false
        .catch (err) =>
            @loading = false
            @error = err?.data or err?.statusText or "Failed to load queues"

    submit: () ->
        return if @submitting
        return unless @form.subject?.trim() and @form.body?.trim()
        @submitting = true
        @error = null
        payload =
            subject: @form.subject
            body: @form.body
            priority: @form.priority
        # Only send queue/requester when set, so the backend's
        # pre_save can pick the org defaults for unset values.
        payload.queue = @form.queue if @form.queue
        payload.requester_email = @form.requester_email if @form.requester_email
        payload.requester_name = @form.requester_name if @form.requester_name

        @http.post("#{@apiUrl}/helpdesk/tickets", payload).then (resp) =>
            ticket = resp.data
            @submitting = false
            @location.path("/helpdesk/#{ticket.id}")
        .catch (err) =>
            @submitting = false
            @error = err?.data or err?.statusText or "Create failed"

    cancel: () -> @location.path("/helpdesk")


angular.module("taigaHelpdesk").controller(
    "HelpdeskCreate", HelpdeskCreateController
)
