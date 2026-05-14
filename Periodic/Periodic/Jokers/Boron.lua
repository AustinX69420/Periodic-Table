local atlas = SMODS.Atlas {
    key = "Boron_Atlas",
    path = "Boron.png", 
    px = 71, 
    py = 95
}

local joker = SMODS.Joker {
    key = "Boron_11",
    rarity = 3,
    pos = { x = 0, y = 0 },
    atlas = 'Boron_Atlas',
    cost = 11,
    blueprint_compat = true,
    config = { extra = { glass_req = 2 } },
    loc_txt = {
        name = 'Boron-11',
        text = {
            "If scored hand contains {C:attention}#1#{} or",
            "more {C:attention}Glass Cards{}, upgrade",
            "level of played {C:attention}poker hand{}.",
            "{C:inactive}(Each Boron {C:attention}doubles{} Glass durability)",
            "{C:inactive}(Current: 1 in {C:attention}#2#{C:inactive} chance)"
        }
    },
    loc_vars = function(self, info_queue, card)
        local current_odds = 4
        if G.GAME and G.GAME.probabilities and G.GAME.probabilities.glass_break_odds then
            current_odds = G.GAME.probabilities.glass_break_odds
        end
        return { vars = { card.ability.extra.glass_req, current_odds } }
    end,

    calculate = function(self, card, context)
        if context.before and not context.repetition then
            local glass_count = 0
            if context.scoring_hand then
                for _, v in ipairs(context.scoring_hand) do
                    if v.config.center == G.P_CENTERS.m_glass and not v.debuff then 
                        glass_count = glass_count + 1 
                    end
                end
            end

            if glass_count >= card.ability.extra.glass_req then
                local levels_to_gain = (glass_count - card.ability.extra.glass_req) + 1
                update_hand_stack(card, context.scoring_name, levels_to_gain)
                return {
                    message = (levels_to_gain > 1 and 'Level Up x'..levels_to_gain..'!') or 'Level Up!',
                    colour = G.C.ATTENTION,
                    card = card
                }
            end
        end
    end,

    update = function(self, card)
        if G.GAME and G.jokers and G.jokers.cards and G.STAGE == G.STAGES.RUN then
            local boron_count = 0
            for _, j in ipairs(G.jokers.cards) do
                if not j.debuff then
                    if j.config.center.key == self.key then
                        boron_count = boron_count + 1
                    elseif (j.config.center.key == 'j_blueprint' or j.config.center.key == 'j_brainstorm') 
                           and j.get_held_joker and j:get_held_joker() 
                           and j:get_held_joker().config.center.key == self.key then
                        boron_count = boron_count + 1
                    end
                end
            end
            G.GAME.probabilities.glass_break_odds = 4 * math.pow(2, boron_count)
        end
    end,

    remove_from_deck = function(self, card, from_debuff)
        G.E_MANAGER:add_event(Event({
            func = function()
                self:update(card)
                return true
            end
        }))
    end,

    add_to_deck = function(self, card, from_debuff)
        self:update(card)
    end
}

return joker