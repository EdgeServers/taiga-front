###
# Copyright (c) 2026-present EdgeServers
###

class OrganizationsListingController
    @.$inject = [
        "$http"
        "$tgConfig"
        "$tgAuth"
        "$tgLocation"
        "$tgConfirm"
    ]

    constructor: (@http, @config, @auth, @location, @confirm) ->
        @apiUrl = @config.get("api") or "/api/v1/"
        @apiUrl = @apiUrl.replace(/\/$/, "")
        @organizations = []
        @loading = true
        @error = null
        @currentOrgId = null
        @.load()

    load: () ->
        @http.get("#{@apiUrl}/organizations").then (resp) =>
            @organizations = resp.data or []
            @loading = false
            @currentOrgId = @.decodeCurrentOrgId()
        , (err) =>
            @loading = false
            @error = err?.data or err?.statusText or "Unknown error"

    decodeCurrentOrgId: () ->
        token = @auth.getToken()
        return null unless token
        parts = token.split(".")
        return null if parts.length < 2
        try
            # Pad base64url to multiple of 4
            payload = parts[1]
            pad = (4 - payload.length % 4) % 4
            payload = payload + "=".repeat(pad)
            json = atob(payload.replace(/-/g, "+").replace(/_/g, "/"))
            return JSON.parse(json).org_id
        catch
            return null

    switchTo: (org) ->
        return if org.id == @currentOrgId
        url = "#{@apiUrl}/auth/switch_org"
        @http.post(url, {org_id: org.id}).then (resp) =>
            data = resp.data or {}
            if data.auth_token
                @auth.setToken(data.auth_token)
            if data.refresh
                @auth.setRefreshToken(data.refresh)
            @currentOrgId = org.id
            # Hard reload so every cached resource is re-fetched
            # under the new org scope.
            window.location.href = "/"
        , (err) =>
            @confirm?.notify?("error", "Failed to switch organization") if @confirm
            @error = err?.data or err?.statusText or "switch failed"


angular.module("taigaOrganizations").controller(
    "OrganizationsListing", OrganizationsListingController
)
