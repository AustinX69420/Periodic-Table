local atlas = SMODS.Atlas {
    key = "Helium_Atlas",
    path = "Helium.png", 
    px = 71,
    py = 95
}

local joker = SMODS.Joker {
    key = "Helium_4",
    rarity = 3,
    pos = { x = 0, y = 0 },
    atlas = 'Helium_Atlas',
    cost = 0,
    blueprint_compat = false,
    loc_txt = {
        name = 'Helium-4',
        text = {
            "Increases the {C:attention}pitch{}",
            "of all game sounds and music.",
        }
    },
    -- Sets global pitch
    add_to_deck = function(self, card, from_debuff)
        G.PITCH_MOD = 1.8
    end,
    -- Pitch Reset
    remove_from_deck = function(self, card, from_debuff)
        G.PITCH_MOD = 1.0
    end,
    -- Debuff check
    update = function(self, card)
        if card.debuff then 
            G.PITCH_MOD = 1.0 
        elseif G.PITCH_MOD ~= 1.8 then
            G.PITCH_MOD = 1.8
        end
    end
}

return joker