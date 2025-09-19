SMODS.Joker{ --You
    key = "you",
    config = {
        extra = {
            soulChips = 1,
            soulMult = 1,
            yes = 0,
            var1 = 0
        }
    },
    loc_txt = {
        ['name'] = 'You',
        ['text'] = {
            [1] = 'Destroys another joker each ante for {X:mult,C:white}x5{} and {X:chips,C:white}x6{}',
            [2] = 'Mult & Chips respectively',
            [3] = 'If it cannot destroy another joker, {C:red}self destructs{}',
            [4] = '{C:inactive}(Currently #2# and #1#){}{}'
        },
        ['unlock'] = {
            [1] = 'Unlocked by default.'
        }
    },
    pos = {
        x = 3,
        y = 0
    },
    display_size = {
        w = 71 * 1, 
        h = 95 * 1
    },
    cost = 40,
    rarity = "randomish_legendary2",
    blueprint_compat = true,
    eternal_compat = true,
    perishable_compat = true,
    unlocked = true,
    discovered = true,
    atlas = 'CustomJokers',
    pools = { ["randomish_mycustom_jokers"] = true },

    loc_vars = function(self, info_queue, card)
        return {vars = {card.ability.extra.soulChips, card.ability.extra.soulMult}}
    end,

    calculate = function(self, card, context)
        if context.end_of_round and context.main_eval and G.GAME.blind.boss  then
            if #G.jokers.cards > 1 then
                return {
                    func = function()
                local destructable_jokers = {}
                for i, joker in ipairs(G.jokers.cards) do
                    if joker ~= card and not joker.getting_sliced then
                        table.insert(destructable_jokers, joker)
                    end
                end
                local target_joker = #destructable_jokers > 0 and pseudorandom_element(destructable_jokers, pseudoseed('destroy_joker')) or nil
                
                if target_joker then
                    if target_joker.ability.eternal then
                        target_joker.ability.eternal = nil
                    end
                    target_joker.getting_sliced = true
                    G.E_MANAGER:add_event(Event({
                        func = function()
                            target_joker:start_dissolve({G.C.RED}, nil, 1.6)
                            return true
                        end
                    }))
                    card_eval_status_text(context.blueprint_card or card, 'extra', nil, nil, nil, {message = "P r o c e e d.", colour = G.C.RED})
                end
                    return true
                end,
                    extra = {
                        func = function()
                    card.ability.extra.soulChips = (card.ability.extra.soulChips) + 6
                    return true
                end,
                            message = "Getting",
                        colour = G.C.GREEN,
                        extra = {
                            func = function()
                    card.ability.extra.soulMult = (card.ability.extra.soulMult) + 5
                    return true
                end,
                            message = "stronger.",
                            colour = G.C.GREEN
                        }
                        }
                }
            elseif #G.jokers.cards == 1 then
                return {
                    func = function()
                card:start_dissolve()
                return true
            end,
                    message = "Destroyed!",
                    extra = {
                        func = function()
                    card.ability.extra.soulMult = 1
                    return true
                end,
                        colour = G.C.BLUE,
                        extra = {
                            func = function()
                    card.ability.extra.soulChips = 1
                    return true
                end,
                            colour = G.C.BLUE
                        }
                        }
                }
            end
        end
        if context.cardarea == G.jokers and context.joker_main  then
                return {
                    x_chips = card.ability.extra.soulChips,
                    extra = {
                        Xmult = card.ability.extra.soulMult
                        }
                }
        end
    end
}