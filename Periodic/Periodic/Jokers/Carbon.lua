SMODS.Atlas({
    key = "Carbon", -- This MUST match the 'atlas' key in your SMODS.Joker below
    path = "Carbon.png", -- The filename in your assets folder
    px = 71,
    py = 95
})
SMODS.Joker {
    key = 'carbon',
    config = { extra = { x_mult = 1, gain = 0.1, required = 3 } },
    rarity = 2,
    pos = { x = 0, y = 0 },
    -- This tells Steamodded to look for "Carbon.png" in the assets folder
    atlas = 'Carbon', 
    cost = 6,
    unlocked = true,
    discovered = true,
    blueprint_compat = true,
	
	loc_txt = {
        name = "Carbon Joker",
        text = {
            "Upon playing {C:attention}#3#{} Diamond cards",
            "in a single hand, increase",
            "the {X:mult,C:white} X-mult {} of this Joker by {X:mult,C:white}#1#{}",
            "{C:inactive}(Currently {X:mult,C:white} X#2# {C:inactive})"
        }
    },

    loc_vars = function(self, info_queue, card)
        return { vars = { card.ability.extra.gain, card.ability.extra.x_mult, card.ability.extra.required } }
    end,

    calculate = function(self, card, context)
        -- Changed from context.before to context.cardarea_selection or context.joker_main 
        -- but for scaling "upon playing," context.before is fine, just use the right hand:
        if context.before and not context.blueprint then
            local diamond_count = 0
            
            -- USE context.full_hand here instead of context.scoring_hand
            for i = 1, #context.full_hand do
                if context.full_hand[i]:is_suit("Diamonds") then
                    diamond_count = diamond_count + 1
                end
            end

            if diamond_count >= card.ability.extra.required then
                card.ability.extra.x_mult = card.ability.extra.x_mult + card.ability.extra.gain
                
                G.E_MANAGER:add_event(Event({
                    func = function() 
                        card_eval_status_text(card, 'extra', nil, nil, nil, {message = 'Upgraded!'})
                        return true
                    end
                }))
            end
        end

        -- This part stays the same to actually give the Mult
        if context.joker_main and card.ability.extra.x_mult > 1 then
            return {
                message = 'X' .. card.ability.extra.x_mult,
                Xmult_mod = card.ability.extra.x_mult
            }
        end
    end
}
