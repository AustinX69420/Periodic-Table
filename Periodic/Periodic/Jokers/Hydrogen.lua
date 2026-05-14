local atlas = SMODS.Atlas {
    key = "Hydrogen_Atlas",
    path = "Hydrogen.png", 
    px = 71,
    py = 95
}

-- Fibonacci
local function get_fibonacci(n)
    if n <= 0 then return to_big(0) end
    if n == 1 then return to_big(2) end
    local a, b = to_big(0), to_big(1)
    for i = 1, n do
        local temp = a + b
        a = b
        b = temp
    end
    return b * 2
end

local Hydrogen_joker = SMODS.Joker {
    key = "Hydrogen_1",
    config = { extra = {} }, 
    rarity = 1,
    pos = { x = 0, y = 0 },
    atlas = 'Hydrogen_Atlas', 
    cost = 6,
    blueprint_compat = true,
    loc_txt = {
        name = 'Hydrogen-1',
        text = { 
            "Gives {C:mult}+#1#{} Mult",
            "{C:inactive}Hydrogen Level: #2#{}",
            "{C:inactive}(Increases permanently when obtained){}"
        }
    },
    loc_vars = function(self, info_queue, card)
        local level = (G.GAME and G.GAME.hydrogen_fusion_level) or 1
        local current_mult = get_fibonacci(level)
        return { vars = { current_mult, level } }
    end,
    add_to_deck = function(self, card, from_debuff)
        if not from_debuff then
            -- Hydrogen level up
            G.GAME.hydrogen_fusion_level = (G.GAME.hydrogen_fusion_level or 0) + 1
            
            G.E_MANAGER:add_event(Event({
                func = function()
                    card:juice_up(0.5, 0.5)
                    attention_text({
                        text = 'Hydrogen Up!',
                        scale = 1.2, 
                        hold = 0.8,
                        major = card,
                        backdrop_col = G.C.MULT,
                        col = G.C.WHITE
                    })
                    return true
                end
            }))
        end
    end,
    
    calculate = function(self, card, context)
        if context.joker_main then
            local val = get_fibonacci(G.GAME.hydrogen_fusion_level or 1)
            
            return {
                mult_mod = val, 
                message = localize { type = 'variable', key = 'a_mult', vars = { val } }
            }
        end
    end
}

return Hydrogen_joker