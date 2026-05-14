SMODS.Atlas {
    key = "Lithium_Atlas",
    path = "Lithium.png", 
    px = 71,
    py = 95
}

SMODS.Joker {
    key = "Lithium_7",
    atlas = "Lithium_Atlas",
    pos = { x = 0, y = 0 },
    rarity = 2,
    cost = 6,
    blueprint_compat = true,
    
    config = { extra = { mult_gain = 3, battery = 0 } },

    loc_txt = {
        name = 'Lithium-7',
        text = {
            "Scored cards in hands of {C:attention}3{} or fewer",
            "give {C:mult}+#1#{} Mult and charge {C:attention}Battery{}.",
            "Discards of {C:attention}3s{} or {C:attention}7s{} also charge Battery.",
            "If played hand has {C:attention}4+{} cards, discharge",
            "{C:attention}Battery{} Mult. {C:red}Resets{} Battery unless",
            "all played cards are {C:attention}3s{} or {C:attention}7s{}.",
            "{C:inactive}(Stored: {C:mult}+#2#{}{C:inactive})"
        }
    },

    loc_vars = function(self, info_queue, card)
        return { vars = { card.ability.extra.mult_gain, card.ability.extra.battery } }
    end,

    calculate = function(self, card, context)
        -- 1. Charge and +3 Mult (Hands of 3 or fewer)
        if context.individual and context.cardarea == G.play then
            if #context.full_hand <= 3 then
                card.ability.extra.battery = card.ability.extra.battery + card.ability.extra.mult_gain
                
                -- mult applies to the scoring card, 
                -- extra.message with focus = card applies to the Joker
                return {
                    mult = card.ability.extra.mult_gain,
                    extra = { focus = card, message = 'Charging!', colour = G.C.MULT },
                    card = context.other_card -- Ensures the Mult pops up on the playing card
                }
            end
        end

        -- 2. Charge from Discards
        if context.discard and not context.other_card.debuff then
            if context.other_card:get_id() == 3 or context.other_card:get_id() == 7 then
                card.ability.extra.battery = card.ability.extra.battery + card.ability.extra.mult_gain
                return {
                    message = 'Charging!',
                    colour = G.C.MULT
                }
            end
        end

        -- 3. Discharge
        if context.joker_main and #context.full_hand > 3 and card.ability.extra.battery > 0 then
            local total_mult = card.ability.extra.battery
            
            local pure_hand = true
            for _, v in ipairs(context.full_hand) do
                if v:get_id() ~= 3 and v:get_id() ~= 7 then
                    pure_hand = false
                    break
                end
            end

            if not pure_hand then
                card.ability.extra.battery = 0
            end

            return {
                mult_mod = total_mult,
                message = 'DISCHARGE!',
                colour = G.C.MULT
            }
        end
    end
}