 #SingleInstance, Force

SetCapsLockState, AlwaysOff

CapsLock::
return

#If GetKeyState("CapsLock", "P")
!e::Run, https://elysium.kinetiq.xyz/address/%Clipboard%
#If


+!e::Run, https://etherscan.io/address/%Clipboard%   ; Shift Alt g
+!b::Run, https://basescan.org/address/%Clipboard%
+!a::Run, https://arbiscan.io/address/%Clipboard%
+!h::Run, http://hyperevmscan.io/address/%Clipboard%
+!u::Run, https://uniscan.xyz/address/%Clipboard%
+!z::Run, https://era.zksync.network/address/%Clipboard%
+!s::Run, https://photon-sol.tinyastro.io/en/lp/%Clipboard%
+!t::Run, https://axiom.trade/t/%Clipboard%/@alphagate?chain=sol
+!p::Run, https://polygonscan.com/address/%Clipboard%
+!f::Run, https://rpc-explorer.vercel.app/address/%Clipboard%
+!w::Run, https://worldscan.org/address/%Clipboard%
+!d::Run, https://monadscan.com/address/%Clipboard%

+!v::Run, https://robinhoodchain.blockscout.com/address/%Clipboard%?tab=contract
+!g::Run, https://robin.etherscan.io/address/%Clipboard%

!s::Run, https://solscan.io/account/%Clipboard% ; alt s 
!w::Run, https://farcaster.xyz/%Clipboard%
!x::Run, https://x.com/%Clipboard%
!z::Run, https://x.com/search?q=%Clipboard%&src=typed_query
!b::Run, https://bscscan.com/address/%Clipboard%
!i::Run, https://explorer.inkonchain.com/address/%Clipboard%

!a::
    KeyWait, a
    KeyWait, a, D T0.35

    if ErrorLevel
    {
        Run, https://arc.etherscan.io/address/%Clipboard%
    }
    else
    {
        Run, https://snowscan.xyz/address/%Clipboard%
    }
Return


!t::Run, https://tronscan.org/#/address/%Clipboard%
!q::Run, https://farcaster.xyz/~/search/recent?q=%Clipboard%

; Ctrl + Alt + Number = GMGN
^!1::Run, https://gmgn.ai/eth/token/%Clipboard%
^!2::Run, https://gmgn.ai/base/token/%Clipboard%
^!3::Run, https://gmgn.ai/bsc/token/%Clipboard%
^!4::Run, https://gmgn.ai/robinhood/token/%Clipboard%
^!5::Run, https://gmgn.ai/hyperevm/token/%Clipboard%

!1::Run, https://gmgn.ai/arc/token/%Clipboard%
!2::Run, https://basedbot.app/token/ink/%Clipboard%
!3::Run, https://basedbot.app/token/avax/%Clipboard%
!4::Run, https://gmgn.ai/elysium/token/%Clipboard%

; Shift + Alt + Number = Defined
+!1::Run, https://defined.fi/eth/%Clipboard%
+!2::Run, https://defined.fi/base/%Clipboard%
+!3::Run, https://defined.fi/bsc/%Clipboard%
+!4::Run, https://defined.fi/robinhood/%Clipboard%
+!5::Run, https://defined.fi/hyperevm/%Clipboard%

; CapsLock + Alt + Number = DexScreener
CapsLock & 1::Run, https://dexscreener.com/ethereum/%Clipboard%
CapsLock & 2::Run, https://dexscreener.com/base/%Clipboard%
CapsLock & 3::Run, https://dexscreener.com/bsc/%Clipboard%
CapsLock & 4::Run, https://dexscreener.com/robinhood/%Clipboard%
CapsLock & 5::Run, https://dexscreener.com/hyperevm/%Clipboard%

::ethad::
    Send, 0x99F1396495cCeaFfE82C9e22b8A6ceB9c6b9336d
Return

:*:[[::
    Send, [$] 
Return

::ark::
    Run, https://platform.arkhamintelligence.com/explorer/address/%Clipboard%
Return

::twit::
    Run, https://twitter.com/%Clipboard%
Return

::blockscan::
    Run, https://blockscan.com/address/%Clipboard%
Return
