-- Add this to your existing ~/.hammerspoon/init.lua file
-- (Keep your existing require("rcmd") line)

-- Define all your blockchain shortcuts
local shortcuts = {
    -- Mirrors Windows main.ahk. Fields: modifiers, key, base URL, suffix (optional),
    -- double-tap base URL (optional; the single-tap URL then waits 0.35 s for a second press)

    -- AHK +!letter (Shift+Alt) = Cmd+Shift on Mac
    {{"cmd", "shift"}, "e", "https://etherscan.io/address/"},
    {{"cmd", "shift"}, "b", "https://basescan.org/address/"},
    {{"cmd", "shift"}, "a", "https://arbiscan.io/address/"},
    {{"cmd", "shift"}, "h", "http://hyperevmscan.io/address/"},
    {{"cmd", "shift"}, "u", "https://uniscan.xyz/address/"},
    {{"cmd", "shift"}, "z", "https://era.zksync.network/address/"},
    {{"cmd", "shift"}, "s", "https://photon-sol.tinyastro.io/en/lp/"},
    {{"cmd", "shift"}, "t", "https://axiom.trade/t/", "/@alphagate?chain=sol"},
    {{"cmd", "shift"}, "p", "https://polygonscan.com/address/"},
    {{"cmd", "shift"}, "f", "https://rpc-explorer.vercel.app/address/"},
    {{"cmd", "shift"}, "w", "https://worldscan.org/address/"},
    {{"cmd", "shift"}, "d", "https://monadscan.com/address/"},
    {{"cmd", "shift"}, "v", "https://robinhoodchain.blockscout.com/address/", "?tab=contract"},
    {{"cmd", "shift"}, "g", "https://robin.etherscan.io/address/"},

    -- AHK !letter (Alt) = Option on Mac
    {{"alt"}, "s", "https://solscan.io/account/"},
    {{"alt"}, "w", "https://farcaster.xyz/"},
    {{"alt"}, "x", "https://x.com/"},
    {{"alt"}, "z", "https://x.com/search?q=", "&src=typed_query"},
    {{"alt"}, "b", "https://bscscan.com/address/"},
    {{"alt"}, "i", "https://explorer.inkonchain.com/address/"},
    {{"alt"}, "a", "https://arc.etherscan.io/address/", nil, "https://snowscan.xyz/address/"},  -- double-tap = snowscan
    {{"alt"}, "t", "https://tronscan.org/#/address/"},
    {{"alt"}, "q", "https://farcaster.xyz/~/search/recent?q="},
    {{"alt"}, "v", "https://www.dextools.io/app/en/tron/pair-explorer/"},  -- Mac only (not in main.ahk)

    -- AHK !1-4 (Alt + number) = Option + number
    {{"alt"}, "1", "https://gmgn.ai/arc/token/"},
    {{"alt"}, "2", "https://basedbot.app/token/ink/"},
    {{"alt"}, "3", "https://basedbot.app/token/avax/"},
    {{"alt"}, "4", "https://gmgn.ai/elysium/token/"},

    -- AHK ^!1-5 (Ctrl + Alt + number) = Caps Lock + Command + number (GMGN)
    {{"cmd", "shift", "alt", "ctrl"}, "1", "https://gmgn.ai/eth/token/"},
    {{"cmd", "shift", "alt", "ctrl"}, "2", "https://gmgn.ai/base/token/"},
    {{"cmd", "shift", "alt", "ctrl"}, "3", "https://gmgn.ai/bsc/token/"},
    {{"cmd", "shift", "alt", "ctrl"}, "4", "https://gmgn.ai/robinhood/token/"},
    {{"cmd", "shift", "alt", "ctrl"}, "5", "https://gmgn.ai/hyperevm/token/"},

    -- AHK +!1-5 (Shift + Alt + number) = Option + Shift + number (Defined)
    -- (Cmd+Shift+3/4/5 are macOS screenshot keys)
    {{"alt", "shift"}, "1", "https://defined.fi/eth/"},
    {{"alt", "shift"}, "2", "https://defined.fi/base/"},
    {{"alt", "shift"}, "3", "https://defined.fi/bsc/"},
    {{"alt", "shift"}, "4", "https://defined.fi/robinhood/"},
    {{"alt", "shift"}, "5", "https://defined.fi/hyperevm/"},

    -- AHK CapsLock & 1-5 = Caps Lock + number (DexScreener)
    -- Karabiner sends Caps Lock as Control+Option+Shift
    {{"alt", "shift", "ctrl"}, "1", "https://dexscreener.com/ethereum/"},
    {{"alt", "shift", "ctrl"}, "2", "https://dexscreener.com/base/"},
    {{"alt", "shift", "ctrl"}, "3", "https://dexscreener.com/bsc/"},
    {{"alt", "shift", "ctrl"}, "4", "https://dexscreener.com/robinhood/"},
    {{"alt", "shift", "ctrl"}, "5", "https://dexscreener.com/hyperevm/"},

    -- AHK CapsLock + Alt + E. Caps Lock already includes Option on the Mac,
    -- so Caps Lock + E and Caps Lock + Option + E both trigger it.
    {{"alt", "shift", "ctrl"}, "e", "https://elysium.kinetiq.xyz/address/"},
}

-- Function to open URL with clipboard content
local function openUrlWithClipboard(baseUrl, suffix)
    local clipboard = hs.pasteboard.getContents()
    if clipboard and clipboard ~= "" then
        local url = baseUrl .. clipboard .. (suffix or "")
        hs.urlevent.openURL(url)
        -- Optional: Show notification
        hs.notify.new({
            title = "Opening URL", 
            informativeText = url,
            withdrawAfter = 2
        }):send()
    else
        -- Show error if clipboard is empty
        hs.notify.new({
            title = "Error", 
            informativeText = "Clipboard is empty",
            withdrawAfter = 2
        }):send()
    end
end

-- Create hotkeys for all shortcuts
for _, shortcut in ipairs(shortcuts) do
    local modifiers = shortcut[1]
    local key = shortcut[2]
    local baseUrl = shortcut[3]
    local suffix = shortcut[4] -- For special cases like Twitter search
    local doubleUrl = shortcut[5] -- Optional double-tap URL (like the AHK KeyWait block)

    if doubleUrl then
        local pending = nil
        hs.hotkey.bind(modifiers, key, function()
            if pending and pending:running() then
                pending:stop()
                pending = nil
                openUrlWithClipboard(doubleUrl, suffix)
            else
                pending = hs.timer.doAfter(0.35, function()
                    pending = nil
                    openUrlWithClipboard(baseUrl, suffix)
                end)
            end
        end)
    else
        hs.hotkey.bind(modifiers, key, function()
            openUrlWithClipboard(baseUrl, suffix)
        end)
    end
end

-- Alternative version using Option key instead of Cmd
-- Uncomment this section if you prefer Option key (closer to Windows Alt)
--[[
local shortcuts_option = {
    -- Shift + Option combinations
    {{"shift", "alt"}, "e", "https://etherscan.io/address/"},
    {{"shift", "alt"}, "b", "https://basescan.org/address/"},
    {{"shift", "alt"}, "g", "https://etherscan.io/token/"},
    
    -- Option combinations
    {{"alt"}, "s", "https://solscan.io/account/"},
    {{"alt"}, "x", "https://x.com/"},
    -- Add more as needed...
}

for _, shortcut in ipairs(shortcuts_option) do
    local modifiers = shortcut[1]
    local key = shortcut[2]
    local baseUrl = shortcut[3]
    local suffix = shortcut[4]
    
    hs.hotkey.bind(modifiers, key, function()
        openUrlWithClipboard(baseUrl, suffix)
    end)
end
--]]

-- Show notification when config is loaded
hs.notify.new({
    title = "Hammerspoon", 
    informativeText = "Blockchain shortcuts loaded!",
    withdrawAfter = 3
}):send()

-- Auto-reload config when this file changes
hs.pathwatcher.new(os.getenv("HOME") .. "/.hammerspoon/", function(files)
    local doReload = false
    for _,file in pairs(files) do
        if file:sub(-4) == ".lua" then
            doReload = true
        end
    end
    if doReload then
        hs.reload()
    end
end):start()

print("Blockchain shortcuts loaded successfully!")
