package mods.auto_dungeon_loot_manager;

import mods.api.Context;
import mods.api.settings.Choice;

/** The three places where the world map's road goes two ways, each with the player's own choice. */
class ForkChoices {
	static inline final DEFAULT = "default";

	/** Map node constants, each with the choice made for it. */
	var froms:Array<String> = [];
	var choices:Array<Choice> = [];

	public function new(ctx:Context) {
		add(ctx, "forkPrison", "PRISON_BOSS", "Prisoner's Keep Boss", "Battleheim 1-1 or Battleheim 1-4", [
			{value: "NORDIC_VILLAGE_A_1", label: "Battleheim 1-1"},
			{value: "NORDIC_VILLAGE_B_1", label: "Battleheim 1-4"}
		]);
		add(ctx, "forkDino", "DINO_2", "Cretaceous Park 1-2", "Cretaceous Park 1-3 or Cretaceous Park 1-4", [
			{value: "DINO_3", label: "Park 1-3"},
			{value: "DINO_4", label: "Park 1-4"}
		]);
		add(ctx, "forkArena", "ARENA_BOSS_2", "Knight Fortress Boss 2", "The Lost Ruins 1-1 or Dark Barrows 2-1", [
			{value: "AZTECH_1", label: "Ruins 1-1"},
			{value: "CATACOMBS_5", label: "Barrows 2-1"}
		]);
	}

	/** The labels of the ways are short, the settings show about 14 letters: `full` has their whole names. */
	function add(ctx:Context, key:String, from:String, name:String, full:String, ways:Array<Dynamic>):Void {
		var all:Array<Dynamic> = [{value: DEFAULT, label: "Default"}];
		for (way in ways)
			all.push(way);
		froms.push(from);
		choices.push(ctx.settings.choice(key, "Next after " + name, full + ". Default: the one not finished yet, or else the first.", all, DEFAULT));
	}

	/** The map node the player wants after this one, or null for the game's own pick. */
	public function after(from:String):String {
		var at = froms.indexOf(from);
		if (at < 0)
			return null;
		var wanted:String = choices[at].value;
		return wanted == DEFAULT ? null : wanted;
	}
}
