-- A player fighting a monster nearby is listed from that monster's nameplate
-- target, during combat and without a mouseover.
function wipe(t) for k in pairs(t) do t[k]=nil end end
local now=1000
function GetTime() return now end
function GetServerTime() return 50000+now end
function GetZoneText() return "Elwynn Forest" end
function GetSubZoneText() return "Northshire Valley" end
function GetRealmName() return "ForeverRealm" end
function GetNormalizedRealmName() return "ForeverRealm" end

-- nameplate1: a wolf fighting "Other Fighter". nameplate2: a wolf fighting us.
local units={
  player={name="Local Player",player=true},
  nameplate1={name="Young Wolf",player=false},
  nameplate1target={name="Other Fighter",player=true},
  nameplate2={name="Young Wolf",player=false},
  nameplate2target={self=true},
}
function UnitExists(u) return units[u]~=nil end
function UnitName(u)
  local e=units[u]
  if not e then return nil end
  if e.self then return "Local Player","ForeverRealm" end
  return e.name,"ForeverRealm"
end
function UnitIsUnit(a,b)
  local ea=units[a]
  return b=="player" and (a=="player" or (ea and ea.self)) or false
end
function UnitIsPlayer(u) local e=units[u]; return e and (e.player or e.self) or false end
function UnitIsConnected() return true end
function UnitIsVisible(u) return units[u]~=nil end
function UnitClass(u) if units[u] and units[u].player then return "Warrior","WARRIOR" end end
function UnitRace(u) if units[u] and units[u].player then return "Human","Human" end end
function UnitFactionGroup() return "Alliance" end
local combat=true
function InCombatLockdown() return combat end
local interactCalls=0
function CheckInteractDistance() interactCalls=interactCalls+1; return true end
function IsInRaid() return false end
function IsInGroup() return false end

SocialForever=nil
SocialForeverDB={players={},remote={},customFlags={},ignored={},migratedIgnoreFlags=true}
dofile("Core.lua"); dofile("Memory.lua"); dofile("Group.lua"); dofile("Detection.lua")
local SF=SocialForever
local S=SF.State
local Detection=SF.Detection
SF.UI.RefreshList=function() end
SF.Sharing.MaybeHello=function() end
SF.Util.InitDB()

local function assertTrue(v,m) if not v then error(m,2) end end
local function assertEqual(a,e,m) if a~=e then error((m or "values differ")..": expected "..tostring(e)..", got "..tostring(a),2) end end

-- The monster's nameplate appears: its target is listed right away.
Detection.OnNameplateAdded("nameplate1")
assertTrue(S.P.mobPlates.nameplate1,"monster nameplate was not tracked")
assertEqual(S.P.nameplateByUnit.nameplate1,nil,"monster must not be stored as a player nameplate")
assertTrue(S.sightings["Other-Fighter"]~=nil,"player fighting the monster was not listed")
assertTrue(S.nearby["Other-Fighter"]~=nil,"player fighting the monster was not published to Nearby")
assertEqual(S.sightings["Other-Fighter"].origins[1],"mob_target","origin must explain the monster target")
assertEqual(interactCalls,0,"protected range check must not run in combat")

-- A monster fighting us never lists ourselves.
Detection.OnNameplateAdded("nameplate2")
assertEqual(S.sightings["Local-Player"],nil,"self listed from a monster's target")

-- A monster switching to a new player lists them on UNIT_TARGET, before Scan.
units.nameplate2target={name="Second Fighter",player=true}
Detection.OnUnitTarget("nameplate2")
assertTrue(S.nearby["Second-Fighter"]~=nil,"UNIT_TARGET did not list the new fighter")

-- Ordinary units ignore UNIT_TARGET; only tracked monster plates count.
units.party1target={name="Not Here",player=true}
Detection.OnUnitTarget("party1")
assertEqual(S.sightings["Not-Here"],nil,"UNIT_TARGET from an untracked unit listed a player")

-- While the monster keeps fighting them, presence stays confirmed.
now=now+30
Detection.ValidatePresence()
assertTrue(S.sightings["Other-Fighter"]~=nil,"fighter dropped while still a monster target")
assertEqual(S.sightings["Other-Fighter"].unconfirmedSince,nil,"live monster target did not confirm presence")

-- The nameplate goes away: tracking stops and the normal grace applies.
Detection.OnNameplateRemoved("nameplate1")
assertEqual(S.P.mobPlates.nameplate1,nil,"removed monster nameplate still tracked")
units.nameplate1target=nil
Detection.ValidatePresence()
assertTrue(S.sightings["Other-Fighter"].unconfirmedSince~=nil,"grace did not start after the monster left")
now=now+SF.Const.STALE_TRACKABLE+1
Detection.ValidatePresence()
assertEqual(S.sightings["Other-Fighter"],nil,"fighter not dropped after the grace")

-- Clearing sightings on a loading screen forgets monster plates too.
Detection.ClearSightings()
assertEqual(next(S.P.mobPlates),nil,"ClearSightings kept monster nameplates")

print("PASS: monster nameplate targets list nearby fighters during combat")
