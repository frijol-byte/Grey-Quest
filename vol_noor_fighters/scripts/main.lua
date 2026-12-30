-- The visitors of Sanctuary's Space Lounge: about 60 % Greys, 20 % Midorians and 20 % the game's random guests.
-- Without this they take the Grey race's look (Vossk). Every other lounge is left alone.

local GREY, MIDORIAN = 7, 3          -- the game's own races (7 has the Grey names and faces)
local GREY_SHARE = 0.75              -- of the 80 % that aren't random guests; the rest are Midorians
local WINGMAN_SHIPS = { "vol_noor_solin", "grey_crescent" }

local host = nil                     -- the race of the visitor being made at Sanctuary

local function at_sanctuary(station)
    return station == game.station("sanctuary")
end

game.patch("AgentGenerator", "LoungeRace", function(original, db, station, fallback)
    if host ~= nil and at_sanctuary(station) then return host end
    return original(db, station, fallback)
end)

game.patch("AgentGenerator", "CreateAgent", function(original, db, station)
    if not at_sanctuary(station) then return original(db, station) end
    host = math.random() < GREY_SHARE and GREY or MIDORIAN
    local ok, agent = pcall(original, db, station)
    host = nil
    if not ok then error(agent) end
    if agent.race == GREY then
        local race = ModRaces.Get("vol_noor_fighters:grey")
        if race ~= nil then agent.modRace = race.race end      -- the mod's own Grey figure
        if agent.offer == AgentOffer.Wingmen then              -- the game would give them pirate ships
            agent.wingmanShips:Clear()
            for _ = 0, agent.wingmen.Count do
                agent.wingmanShips:Add(game.ship(WINGMAN_SHIPS[math.random(#WINGMAN_SHIPS)]))
            end
        end
    end
    return agent
end)
