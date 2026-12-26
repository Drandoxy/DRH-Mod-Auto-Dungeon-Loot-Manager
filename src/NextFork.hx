package mods.auto_dungeon_loot_manager;

import facade.DBFacade;
import facade.GameMasterLocale;
import facade.Locale;
import gameMasterDictionary.GMMapNode;
import openfl.display.DisplayObjectContainer;
import openfl.text.TextField;

/** Points the results screen's Next at the way the player chose where the road goes two ways. */
class NextFork {
	var facade:DBFacade;
	var choices:ForkChoices;

	/** The results screen's section last seen, and the next dungeon the game picked for it. */
	var section:Dynamic;
	var picked:GMMapNode;

	public function new(facade:DBFacade, choices:ForkChoices) {
		this.facade = facade;
		this.choices = choices;
	}

	/** Often, while the results are up: a choice changed meanwhile counts too. */
	public function update(shown:Dynamic):Void {
		if (shown == null || Std.string(Reflect.field(shown, "mTypeOfPopup")) != "VICTORY")
			return;
		if (shown != section) {
			section = shown;
			picked = cast Reflect.field(shown, "mNextDungeon");
		}
		var current:GMMapNode = cast Reflect.field(shown, "mCurrentDungeon");
		if (current == null || picked == null)
			return;
		var wanted = way(current);
		if (wanted == null)
			wanted = picked;
		if (Reflect.field(shown, "mNextDungeon") == wanted)
			return;
		Reflect.setField(shown, "mNextDungeon", wanted);
		show(wanted);
	}

	/** The way chosen, when the hero may enter it; the game's own pick stays otherwise. */
	function way(current:GMMapNode):GMMapNode {
		var constant = choices.after(current.Constant);
		if (constant == null)
			return null;
		var children:Array<Dynamic> = cast current.ChildNodes;
		for (child in children) {
			var node = Std.downcast(child, GMMapNode);
			if (node != null && node.Constant == constant)
				return playable(node) ? node : null;
		}
		return null;
	}

	/** The game's own rule: open already, or its level and trophies are reached. */
	function playable(node:GMMapNode):Bool {
		var account = facade.dbAccountInfo;
		if (account.inventoryInfo.mapnodes1.itemFor(node.Id) != null)
			return true;
		var level:Int = account.activeAvatarInfo.ogLevel;
		var trophies:Int = account.trophies;
		var needsLevel:Int = node.LevelRequirement;
		var needsTrophies:Int = node.TrophyRequirement;
		return needsLevel <= level && needsTrophies <= trophies;
	}

	/** The dungeon's name and XP on the results screen, as the game writes them. */
	function show(node:GMMapNode):Void {
		var popup:DisplayObjectContainer = cast Reflect.field(section, "mPopup");
		var title:TextField = cast popup.getChildByName("message_label");
		if (title != null) {
			// The game moves the name down to its middle each time: from where it was at first
			var moved = title.height - (title.textHeight + 4) * title.scaleY;
			if (moved > 0)
				title.y -= moved / 2;
			Reflect.callMethod(section, Reflect.field(section, "setDungeonName"), [GameMasterLocale.getGameMasterSubString("DUNGEON_NAME", node.Constant)]);
		}
		var bonus:TextField = cast popup.getChildByName("dungeonXp_label");
		if (bonus != null)
			bonus.text = Std.string(node.CompletionXPBonus) + Locale.getString("WORLD_MAP_BONUS_XP");
	}

	public function clear():Void {
		section = null;
		picked = null;
	}
}
