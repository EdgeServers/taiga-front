###
# Copyright (c) 2026-present EdgeServers
###

class PortalSubmitController
    @.$inject = [
        "$tgHttp"
        "$tgConfig"
        "$tgLocation"
        "$routeParams"
    ]

    constructor: (@http, @config, @location, @routeParams) ->
        @apiUrl = (@config.get("api") or "/api/v1/").replace(/\/$/, "")
        @orgSlug = @routeParams.orgSlug
        @org = null
        @loading = true
        @submitting = false
        @error = null
        @result = null  # {access_token, portal_url, sequence_no} after submit
        @form =
            subject: ""
            body: ""
            requester_email: ""
            requester_name: ""
        @.loadOrg()

    loadOrg: () ->
        @http.get("#{@apiUrl}/portal/orgs/#{@orgSlug}").then (resp) =>
            @org = resp.data
            @loading = false
        , (err) =>
            @loading = false
            @error = err?.data or "Could not load portal."

    submit: () ->
        return if @submitting
        return unless @form.subject?.trim() and @form.requester_email?.trim()
        @submitting = true
        @error = null
        body =
            subject: @form.subject.trim()
            body: @form.body or ""
            requester_email: @form.requester_email.trim()
            requester_name: @form.requester_name or ""
        @http.post("#{@apiUrl}/portal/orgs/#{@orgSlug}/tickets", body).then (resp) =>
            @result = resp.data
            @submitting = false
        , (err) =>
            @submitting = false
            @error = err?.data?.detail or err?.data or "Submission failed"

    backHome: () ->
        @location.path("/portal/#{@orgSlug}")


angular.module("taigaPortal").controller(
    "PortalSubmit", PortalSubmitController
)
