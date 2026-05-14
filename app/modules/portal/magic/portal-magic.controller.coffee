###
# Copyright (c) 2026-present EdgeServers
###

class PortalMagicController
    @.$inject = [
        "$tgHttp"
        "$tgConfig"
        "$tgLocation"
        "$routeParams"
    ]

    constructor: (@http, @config, @location, @routeParams) ->
        @apiUrl = (@config.get("api") or "/api/v1/").replace(/\/$/, "")
        @token = @routeParams.token
        @loading = true
        @error = null
        @ticket = null
        @comments = []
        @reply = body: ""
        @submitting = false
        @.load()

    load: () ->
        @http.get("#{@apiUrl}/portal/tickets/by-token/#{@token}").then (resp) =>
            @ticket = resp.data?.ticket
            @comments = resp.data?.comments or []
            @loading = false
        , (err) =>
            @loading = false
            @error =
                if err?.status == 404 then "This ticket link is invalid or has expired."
                else (err?.data or "Could not load ticket.")

    submitReply: () ->
        return if @submitting
        return unless @reply.body and @reply.body.trim()
        @submitting = true
        @http.post(
            "#{@apiUrl}/portal/tickets/by-token/#{@token}/comments",
            {body: @reply.body.trim()}
        ).then (resp) =>
            @comments.push(resp.data)
            @reply.body = ""
            @submitting = false
        , (err) =>
            @submitting = false
            @error = err?.data?.detail or err?.data or "Reply failed"


angular.module("taigaPortal").controller(
    "PortalMagic", PortalMagicController
)
