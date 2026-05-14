###
# Copyright (c) 2026-present EdgeServers
###

class PortalLoginController
    @.$inject = [
        "$tgHttp"
        "$tgConfig"
        "$tgLocation"
        "$routeParams"
        "$tgAuth"
        "$tgStorage"
    ]

    constructor: (@http, @config, @location, @routeParams, @auth, @storage) ->
        @apiUrl = (@config.get("api") or "/api/v1/").replace(/\/$/, "")
        @orgSlug = @routeParams.orgSlug
        @form = username: "", password: ""
        @submitting = false
        @error = null

    submit: () ->
        return if @submitting
        return unless @form.username and @form.password
        @submitting = true
        @error = null
        @http.post("#{@apiUrl}/auth", {
            type: "normal"
            username: @form.username
            password: @form.password
        }).then (resp) =>
            data = resp.data or {}
            if data.auth_token
                @storage.set("token", data.auth_token)
            if data.refresh
                @storage.set("refresh", data.refresh)
            @submitting = false
            @location.path("/portal/#{@orgSlug}/tickets")
        , (err) =>
            @submitting = false
            @error = err?.data?.detail or "Your username or password is incorrect."


angular.module("taigaPortal").controller(
    "PortalLogin", PortalLoginController
)
