###
# Copyright (c) 2026-present EdgeServers
###

class PortalLandingController
    @.$inject = [
        "$tgHttp"
        "$tgConfig"
        "$tgLocation"
        "$routeParams"
        "$tgAuth"
    ]

    constructor: (@http, @config, @location, @routeParams, @auth) ->
        @apiUrl = (@config.get("api") or "/api/v1/").replace(/\/$/, "")
        @orgSlug = @routeParams.orgSlug
        @loading = true
        @error = null
        @org = null
        @isAuthenticated = !!@auth.getToken()
        @.load()

    load: () ->
        @http.get("#{@apiUrl}/portal/orgs/#{@orgSlug}").then (resp) =>
            @org = resp.data
            @loading = false
        , (err) =>
            @loading = false
            @error =
                if err?.status == 404 then "We can't find a portal for '#{@orgSlug}'."
                else (err?.data or "Could not load portal.")

    goSubmit: () ->
        @location.path("/portal/#{@orgSlug}/submit")

    goLogin: () ->
        @location.path("/portal/#{@orgSlug}/login")

    goRegister: () ->
        @location.path("/portal/#{@orgSlug}/register")

    goDashboard: () ->
        @location.path("/portal/#{@orgSlug}/tickets")


angular.module("taigaPortal").controller(
    "PortalLanding", PortalLandingController
)
