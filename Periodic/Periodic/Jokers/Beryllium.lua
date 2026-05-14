local atlas = SMODS.Atlas {
    key = "Beryllium_Atlas",
    path = "Beryllium.png", 
    px = 71, py = 95
}

local joker = SMODS.Joker {
    key = "Beryllium_9",
    rarity = 3,
    pos = { x = 0, y = 0 },
    atlas = 'Beryllium_Atlas',
    cost = 9,
    blueprint_compat = true,
    config = { extra = { x_mult = 3, tax = 5 } },
    loc_txt = {
        name = 'Beryllium-9',
        text = {
            "Highly {C:attention}Toxic{}: Costs {C:money}$#1#{} at",
            "the end of every round.",
            "Gives {X:mult,C:white} X#2# {} Mult."
        }
    },
    loc_vars = function(self, info_queue, card)
        return { vars = { card.ability.extra.tax, card.ability.extra.x_mult } }
    end,

    calculate = function(self, card, context)
        -- Mult
        if context.joker_main then
            return {
                message = 'X' .. card.ability.extra.x_mult .. ' Mult',
                Xmult_mod = card.ability.extra.x_mult
            }
        end

        -- The Tax Man Cometh
        if context.end_of_round and not context.blueprint and not context.repetition then
            if context.game_over == false then
                ease_dollars(-card.ability.extra.tax)
                return {
                    message = '-$' .. card.ability.extra.tax,
                    colour = G.C.MONEY
                }
            end
        end
    end,
    
    add_to_deck = function(self, card, from_debuff) end,
    remove_from_deck = function(self, card, from_debuff) end,
    update = function(self, card) end
}

return joker