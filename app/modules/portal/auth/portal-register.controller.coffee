###
# Copyright (c) 2026-present EdgeServers
###

class PortalRegisterController
    @.$inject = [
        "$tgHttp"
        "$tgConfig"
        "$tgLocation"
        "$routeParams"
        "$tgStorage"
    ]

    constructor: (@http, @config, @location, @routeParams, @storage) ->
        @apiUrl = (@config.get("api") or "/api/v1/").replace(/\/$/, "")
        @orgSlug = @routeParams.orgSlug
        @form =
            username: ""
            email: ""
            full_name: ""
            password: ""
        @submitting = false
        @error = null

    submit: () ->
        return if @submitting
        return unless @form.username and @form.email and @form.password
        @submitting = true
        @error = null
        @http.post("#{@apiUrl}/portal/orgs/#{@orgSlug}/register", @form).then (resp) =>
            data = resp.data or {}
            if data.auth_token
                @storage.set("token", data.auth_token)
            if data.refresh
                @storage.set("refresh", data.refresh)
            @submitting = false
            @location.path("/portal/#{@orgSlug}/tickets")
        , (err) =>
            @submitting = false
            @error = err?.data?.detail or err?.data or "Registration failed."


angular.module("taigaPortal").controller(
    "PortalRegister", PortalRegisterController
)
