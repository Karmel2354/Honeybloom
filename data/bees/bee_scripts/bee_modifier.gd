class_name BeeModifier extends Resource

enum EffectType {
	NONE,
	COLOR_FLAT,        # +value do wartości karty danego koloru
	COLOR_MULT,        # *value do sumy danego koloru
	GLOBAL_MULT,       # *value do całego wyniku tury
	ROUND_START_GOLD,  # +value nektaru na start rundy/poziomu
	
	PLAY_COUNT_DELTA,  # +value / -value do limitu zagranych kart (np. +1 lub -1)
	FLAT_TURN_DELTA,   # +value / -value stałych punktów w turze (np. -10)
	DRAW_COUNT_DELTA,  # +value do dobieranych kart w turze (np. +1 lub +2)
	RETURN_UNPLAYED,   # oddaje value niezagraną kartę do talii
	EXTRA_TURN_EMPTY,  # dodatkowa tura po zużyciu kart
	SKIP_FOR_DOUBLE,   # pominięcie tury raz na rundę -> x2 w następnej
	BEST_COLOR_ONLY,   # liczy się tylko kolor z największą liczbą punktów
	SHOP_DISCOUNT_PCT, # -value% cen w sklepie (np. 20.0)
	NECTAR_GAIN_PCT,   # -value% lub +value% nektaru przy zagraniu/turze (np. -10.0)
	FREE_SHOP_ITEM_TAX # 1 darmowy item w sklepie, reszta +value% (np. 50.0)
}

@export var effect_type: EffectType = EffectType.NONE
@export var target_color: String = "" # "r", "b", "y", "w" lub puste
@export var value: float = 0.0
