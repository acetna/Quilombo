local function odds(card)
    local d = card.ability.extra.chance
    if SMODS.get_probability_vars and SMODS.pseudorandom_probability then
        return SMODS.get_probability_vars(card, 1, d, 'qui_daydreamer')
    end
    return (G.GAME.probabilities or {}).normal or 1, d
end

local function daydream(card)
    if SMODS.get_probability_vars and SMODS.pseudorandom_probability then
        return SMODS.pseudorandom_probability(card, 'cosmicray', 1, card.ability.extra.chance, 'qui_daydreamer')
    end
    local n, d = odds(card)
    return pseudorandom('cosmicray') < n / d
end

--Daydreamer
SMODS.Joker {
    key= "daydreamer",
    atlas = "commons",
    pos = { x = 0, y = 0},
    rarity = 1,
    unlocked = true,
    discovered = true,
    blueprint_compat = true,
    cost = 4,
    loc_txt = {
        name = "Daydreamer",
        text = {
            "Every played hand has",
            "a {C:green}#1# in #2#{} chance to upgrade",
            "a random visible {C:attention}poker hand{}"
        }
    },
    config = { extra = { chance = 4 } },
    loc_vars = function(self, info_queue, card)
            return { vars = { odds(card) } }
        end,
    calculate = function(self, card, context)

        if context.before and daydream(card) then
            local visible = {}
            for _, name in ipairs(G.handlist) do
                local hand = G.GAME.hands[name]
                if hand and hand.visible then visible[#visible + 1] = name end
            end
            if #visible == 0 then return end
            local _hand = pseudorandom_element(visible, pseudoseed('cosmicray2'))
            card_eval_status_text(context.blueprint_card or card, 'extra', nil, nil, nil, {message = localize('k_level_up_ex')})
            update_hand_text({sound = 'button', volume = 0.7, pitch = 0.8, delay = 0.3}, {handname=localize(_hand, 'poker_hands'),chips = G.GAME.hands[_hand].chips, mult = G.GAME.hands[_hand].mult, level=G.GAME.hands[_hand].level})
            level_up_hand(context.blueprint_card or card, _hand, nil, 1)
            update_hand_text({sound = 'button', volume = 0.7, pitch = 1.1, delay = 0}, {handname=localize(context.scoring_name, 'poker_hands'),chips = G.GAME.hands[context.scoring_name].chips, mult = G.GAME.hands[context.scoring_name].mult, level=G.GAME.hands[context.scoring_name].level})
        end



    end
}

-- Querying a card (e.g. a tooltip) must never grow the Joker.
local chip_bonus = Card.get_chip_bonus
function Card:get_chip_bonus(...)
    if G.play and self.area == G.play and next(SMODS.find_card('j_qui_sleepy_joker')) then
        return 0
    end
    return chip_bonus(self, ...)
end

--Sleepy Joker
SMODS.Joker {
    key= "sleepy_joker",
    atlas = "commons",
    pos = { x = 1, y = 0},
    rarity = 1,
    unlocked = true,
    discovered = true,
    blueprint_compat = true,
    perishable_compat = false,
    cost = 5,
    loc_txt = {
        name = "Sleepy Joker",
        text = {
            "Gains {C:chips}1/#2#{} of the Chips",
            "of every scoring card",
            "Cancels base, enhancement and Foil Chips",
            "{C:inactive}(Currently {}{C:chips}+#1#{}{C:inactive} Chips){}"
        }
    },
    config = { extra = {chiptotal = 0, divisor = 10} },
    loc_vars = function(self, info_queue, card)
            return { vars = { math.floor(card.ability.extra.chiptotal), (card.ability.extra.divisor or 10) } }
        end,
    calculate = function(self, card, context)
        if context.individual and context.cardarea == G.play and not context.blueprint then
            local playing = context.other_card
            if playing.debuff then return end
            local foil = playing.edition and playing.edition.foil and playing.edition.chips or 0
            local extra = card.ability.extra
            extra.chiptotal = extra.chiptotal + (chip_bonus(playing) + foil) / (extra.divisor or 10)
            -- Every copy grows, but the edition is only scored once.
            local first = SMODS.find_card('j_qui_sleepy_joker')[1]
            return {
                message = 'ZZZ', colour = G.C.RED,
                chips = first == card and foil ~= 0 and -foil or nil
            }
        end

        if context.joker_main then
            return {
                chips = math.floor(card.ability.extra.chiptotal),
            }
        end


    end
}