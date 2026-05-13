###
# Copyright (c) 2026-present EdgeServers
###

class OrganizationsListingController
    @.$inject = [
        "$tgHttp"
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
        @showCreate = false
        @newOrg = {slug: "", name: ""}
        @creating = false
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

    toggleCreate: () ->
        @showCreate = !@showCreate
        @newOrg = {slug: "", name: ""} if @showCreate

    autoSlug: () ->
        # Soft hint: when the user types a name and hasn't manually
        # touched slug, fill it in slugified form.
        return if @newOrg._slugTouched
        s = (@newOrg.name or "").toLowerCase()
            .replace(/[^a-z0-9\s-]/g, "")
            .replace(/\s+/g, "-")
            .replace(/-+/g, "-")
            .replace(/^-|-$/g, "")
        @newOrg.slug = s

    submitCreate: () ->
        return if @creating
        return unless @newOrg.slug?.trim() and @newOrg.name?.trim()
        @creating = true
        @error = null
        body =
            slug: @newOrg.slug.trim()
            name: @newOrg.name.trim()
        @http.post("#{@apiUrl}/organizations", body).then (resp) =>
            @creating = false
            @showCreate = false
            @newOrg = {slug: "", name: ""}
            @.load()  # refresh the list — the new org appears via auto-membership
        , (err) =>
            @creating = false
            @error = err?.data or err?.statusText or "Create failed"


angular.module("taigaOrganizations").controller(
    "OrganizationsListing", OrganizationsListingController
)
