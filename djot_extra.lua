local djot_extra = {
    _VERSION = "djot_extra v0.1",
    _DESCRIPTION = "A rock that is able to process djot files with metadata",
    _URL = "https://github.com/soapdog/lua-djot-extra",
    _LICENSE = "MIT"
}

local djot = require "djot"
local yaml = require "yaml"

local fm_token_start = "<!--"
local fm_token_end = "-->"


local function fetchMetadata(fullText)
    local metadata
    local justDjot
    local status
    local ts_pos_start, ts_pos_end = string.find(fullText, fm_token_start)
    local te_pos_start, te_pos_end = string.find(fullText, fm_token_end)

    if ts_pos_start ~= nil and ts_pos_end ~= nil and te_pos_start ~= nil and te_pos_end ~= nil then
        metadata = string.sub(fullText, ts_pos_end+2, te_pos_start-1)

        status, metadata = pcall(yaml.load, metadata)

        if not status then
            metadata = nil
        end

        justDjot = string.sub(fullText, te_pos_end+2, #fullText)
    else
        metadata = nil
        justDjot = fullText
    end


    return {metadata = metadata, djot = justDjot}
end

function djot_extra.set_metadata_delimiters(startDelimiter, endDelimiter)
    fm_token_start = startDelimiter
    fm_token_end = endDelimiter
end

function djot_extra.from_file(path)
    local f = assert (io.open (path, "rb"))
    local src = f:read("*all")
    f:close()
    return djot_extra.from_string(src)
end

function djot_extra.from_string(text)
    local src = fetchMetadata(text)
    local doc = djot.parse(src.djot)
    local html = djot.render_html(doc)
    return html, src.metadata
end


return djot_extra