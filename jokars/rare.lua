local function six_count(cards)
    local count = 0
    for _, v in ipairs(cards or {}) do
        if v:get_id() == 6 then count = count + 1 end
    end
    return count
end

local function bargain_mult(card)
    return card.ability.extra.Xmult ^ six_count(G.playing_cards)
end

local function check_bargain(card)
    if card.debuff or not G.hand or not G.jokers or card.area ~= G.jokers then return end
    if G.GAME.qui_claimed or six_count(G.hand.cards) ~= 3 then return end
    -- Do not destroy cards, resize the hand or retain references in save data.
    G.GAME.qui_claimed = true
    local run = G.GAME
    G.E_MANAGER:add_event(Event({
        trigger = 'after', delay = 0.1,
        func = function()
            if G.GAME == run and G.STATE ~= G.STATES.GAME_OVER then
                G.STATE = G.STATES.GAME_OVER
                G.STATE_COMPLETE = false
                if not run.won and not run.seeded and not run.challenge then
                    G.PROFILES[G.SETTINGS.profile].high_scores.current_streak.amt = 0
                end
                G:save_settings()
                G.FILE_HANDLER.force = true
            end
            return true
        end
    }))
end

-- Faustian Bargain
SMODS.Joker {
	key = 'faustian_bargain',
	loc_txt = {
		name = 'Faustian Bargain',
		text = {
      "This joker's {X:mult,C:white}X{} Mult is multiplied",
      "by {X:mult,C:white}X#1#{} for every {C:attention}6{} in your {C:attention}full deck{}",
      "If your hand ever contains exactly",
      "three {C:attention}6s{} {S:1.5,C:red,E:2}YOU LOSE.{}",
      "{C:inactive}(Currently {X:mult,C:white}X#2#{C:inactive} Mult)"

		}
	},
	config = { extra = { Xmult = 1.5 } },
	loc_vars = function(self, info_queue, card)
        return { vars = { card.ability.extra.Xmult, bargain_mult(card) } }
	end,
	rarity = 3,
	atlas = 'rares',
	pos = { x = 0, y = 0 },
  soul_pos = { x = 1, y = 0},
	cost = 9,
  unlocked = true,
  discovered = true,
  blueprint_compat = true,
	calculate = function(self, card, context)
        if context.joker_main then return { xmult = bargain_mult(card) } end
        if context.blueprint then return end
        if context.hand_drawn or context.other_drawn or context.before
            or context.discard or context.after or context.first_hand_drawn then
            check_bargain(card)
        elseif context.using_consumeable or context.open_booster then
            G.E_MANAGER:add_event(Event({trigger = 'after', delay = 0.01,
                func = function() check_bargain(card); return true end}))
        end
    end
}

--Fine Wine

SMODS.Joker {
  key= "fine_wine",
  atlas = "rares",
  pos = { x = 2, y = 0},
  rarity = 3,
  unlocked = true,
  discovered = true,
  blueprint_compat = false,
  cost = 8,
  loc_txt = {
      name = "Fine Wine",
      text = {
          "{C:attention}Ice Cream, Popcorn, Seltzer,{}",
          "{C:attention}Turtle Bean and Ramen{}",
          "grow instead of decaying"
      }
  }
}

-- prosopagnosia
SMODS.Joker {
  key= "prosopagnosia",
  atlas = "rares",
  pos = { x = 3, y = 0},
  rarity = 3,
  unlocked = true,
  discovered = true,
  blueprint_compat = false,
  cost = 10,
  loc_txt = {
      name = "Prosopagnosia",
      text = {
          "{C:attention}Face cards{} match each other",
          "in rank groups and count as",
          "{C:attention}J, Q and K{} for base Joker checks",
          "{C:inactive}(Does not change straights){}"
      }
  }
}
