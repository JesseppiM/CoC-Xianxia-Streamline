/**
 * ...
 * @author Ormael
 */
package classes.Scenes
{
import classes.*;
import classes.BodyParts.*;
import classes.GeneticMemories.*;
import classes.GlobalFlags.kFLAGS;
import classes.IMutations.*;
import classes.Items.*;
import classes.Items.Dynamic.DynamicWeapon;
import classes.Races.BansheeRace;
import classes.Scenes.Areas.DeepSea.Kraken;
import classes.Scenes.Areas.Mountain.Minotaur;
import classes.Scenes.Camp.CampStatsAndResources;
import classes.Scenes.Dungeons.D3.Lethice;
import classes.Scenes.Dungeons.D3.SuccubusGardener;
import classes.Scenes.Dungeons.DesertCave.SandMother;
import classes.Scenes.Dungeons.EbonLabyrinth.*;
import classes.Scenes.Explore.Pierce;
import classes.Scenes.Monsters.Malikore;
import classes.Scenes.NPCs.AetherTwinsFollowers;
import classes.Scenes.NPCs.Alvina;
import classes.Scenes.NPCs.Aria;
import classes.Scenes.NPCs.Belisa;
import classes.Scenes.NPCs.BelisaFollower;
import classes.Scenes.NPCs.Carrera;
import classes.Scenes.NPCs.DivaScene;
import classes.Scenes.NPCs.DriderTown;
import classes.Scenes.NPCs.EvangelineFollower;
import classes.Scenes.NPCs.Galia;
import classes.Scenes.NPCs.Lilith;
import classes.Scenes.NPCs.LilyFollower;
import classes.Scenes.NPCs.RyuBiDragon;
import classes.Scenes.NPCs.Sonya;
import classes.Scenes.NPCs.TyrantiaFollower;
import classes.Scenes.NPCs.WaizAbi;
import classes.Scenes.Places.Boat.Marae;
import classes.Scenes.Places.HeXinDao.AdventurerGuild;
import classes.Scenes.Dungeons.DeepCave.Zetaz;
import classes.Scenes.Dungeons.Factory.OmnibusOverseer;
import classes.Scenes.Dungeons.DemonLab.Incels;
import classes.Scenes.Dungeons.EbonLabyrinth.Draculina;
import classes.Stats.Buff;
import classes.Scenes.Places.RuinedTownRebuilt;

import coc.view.ButtonData; // MOD: cheat menu revamp
import coc.view.ButtonDataList;
import classes.Mods.ModTextInput; // MOD: cheat menu revamp

use namespace CoC;

public class TestMenu extends BaseContent
	{
	// ===== MOD: Cheat menu revamp (start) =====
	// Everything between "Cheat menu revamp (start)" and "(end)" was rewritten by the cheat-menu mod.
	// The old 59-button front page is replaced by headed sections. Every old button lives in one of them;
	// see CoC project\build\CHEAT_MENU_CHANGES.md for the full old -> new list.
	// The cheat functions themselves are unchanged; most of them end with doNext(SoulforceCheats),
	// which now brings you back to the section you were in instead of the front page.

	/** Section the player is currently browsing (null = front page). */
	private static var cheatSection:Function = null;
	/** Last text typed into the item search box. */
	private static var cheatLastSearch:String = "";
	private static const CHEAT_RED:String = "<font color=\"#b00000\">";

	/**
	 * MOD: EDIT THIS LIST to change the Favorites page.
	 * Each entry is [button label, function to run, one-line explanation]. Up to 14 entries fit on one page.
	 */
	private function cheatFavoritesList():Array {
		return [
			["Refill SF", refillSoulforce, "Fill your Soulforce to its maximum."],
			["+10,000 Gems", cheatFavGems, "Add 10,000 gems."],
			["+1 Level", cheatFavLevel, "Gain 1 level, with its stat and perk points."],
			["+5 Perk Pts", cheatFavPerkPoints, "Add 5 perk points."],
			["+10,000 EXP", cheatFavXP, "Add 10,000 experience points."],
			["Identify All", identifyAll, "Identify every unidentified weapon you are carrying or wielding."],
			["Uncurse All", uncurseAll, "Remove curses from every cursed weapon you are carrying or wielding."],
			["Insta-house", instaHouse, "Instantly build your camp cabin, with a bed."],
			["Set Amount...", cheatSetAmountsMenu, "Type an exact number for gems, EXP, level, perk points or any of the 8 main stats."]
		];
	}

	public function SoulforceCheats():void {
		if (cheatSection != null) {
			cheatSection();
			return;
		}
		cheatFrontPage();
	}

	private function cheatFrontPage():void {
		cheatSection = null;
		ModTextInput.hide();
		clearOutput();
		outputText("<b>Cheat Menu</b>\n\nPick a section. Hover over any button to see what it does.");
		outputText("\nButtons marked <b>(!)</b> are risky. They ask you to confirm before they run.");
		outputText("\n\nAscension points: " + player.ascensionPerkPoints);
		outputText("\nCorruption: " + player.cor);
		outputText("\nSoul drain perk v1: " + player.perkv1(PerkLib.SoulDrain));
		outputText("\nAnthill Expansion: " + flags[kFLAGS.ANTHILL_EXPANSION]);
		menu();
		addButton(0, "Edit Character", cheatOpen, cheatEditCharacter).hint("Stats, levels, perk points, gems, EXP, body and transformation cheats. Includes typing an exact amount.");
		addButton(1, "Spawn Items", cheatOpen, cheatSpawnItems).hint("Search for any item by name, or browse equipment, other items and materials.");
		addButton(2, "Test Scene", cheatTestScene).hint("Start any scene in the game directly, sorted into groups: Sex Scenes, Story & Flags, Event Perks, Followers, Shops, Miscellaneous.");
		addButton(3, "Favorites", cheatOpen, cheatFavorites).hint("One-click shortcuts to the most used cheats.");
		addButton(4, "Perks & Jobs", cheatOpen, cheatPerksJobs).hint("Perk bundles, hidden/prestige jobs, hex spells and perk removal.");
		addButton(5, "Camp & NPCs", cheatOpen, cheatCampNPCs).hint("Instant cabin, recruiting or levelling camp followers, and NPC story helpers.");
		addButton(6, "Fights&Places", cheatOpen, cheatFightsPlaces).hint("Start a test fight with an enemy, or visit the rebuilt mouse town.");
		addButton(7, "Toggles", cheatOpen, cheatToggles).hint("On/off cheats, each showing whether it is currently ON or OFF.");
		addButton(8, "(!) Fixes", cheatOpen, cheatFixes).hint("Old one-off bug fixes for broken saves. Most are outdated. Only use one if you know your save has that bug.");
		addButton(9, "(!) Testing", cheatOpen, cheatTesting).hint("The developers' test buttons. Use only if you are sure: outdated tests may break something.");
		addButton(10, "Old Debug Menu", SceneLib.debugMenu.accessDebugMenu).hint("The game's older debug menu. Who knows what it hides?");
		addButton(14, "Back", cheatLeave);
	}

	/** MOD (Test Scene grouping): opens the grouped Test Scene screen; its Back returns to this front page. */
	private function cheatTestScene():void {
		cheatSection = null;
		SceneLib.debugMenu.testScene(cheatFrontPage);
	}

	private function cheatOpen(section:Function):void {
		cheatSection = section;
		section();
	}

	private function cheatLeave():void {
		cheatSection = null;
		ModTextInput.hide();
		playerMenu();
	}

	private function cheatOnOff(on:Boolean):String {
		return on ? "ON" : "OFF";
	}

	/** Adds a risky button: "(!)" in front of the label, and a Yes/No confirm page before it runs. */
	private function cheatAddRisky(bd:ButtonDataList, label:String, action:Function, hint:String, warning:String):ButtonData {
		return bd.add("(!)" + label, curry(cheatConfirm, label, warning, action), hint + "\n\n<b>Risky:</b> " + warning);
	}

	private function cheatConfirm(label:String, warning:String, action:Function):void {
		clearOutput();
		outputText("<b>" + label + "</b>\n\n");
		outputText(CHEAT_RED + "<b>Warning:</b> " + warning + "</font>");
		outputText("\n\nIf you are not sure, save your game to a spare slot first.\n\nRun it?");
		menu();
		addButton(0, "Yes, run it", function ():void {
			clearOutput();
			action();
		});
		addButton(1, "No", SoulforceCheats);
	}

	// ---------- Section: Edit Character ----------
	private function cheatEditCharacter():void {
		clearOutput();
		outputText("<b>Edit Character</b>\n\nChange your stats, level, points, body and race.");
		outputText("\n\nLevel " + player.level + ", Gems " + player.gems + ", EXP " + player.XP + ", Perk points " + player.perkPoints + ".");
		var bd:ButtonDataList = new ButtonDataList();
		bd.add("Set Amount...", cheatSetAmountsMenu, "Type an exact number for gems, EXP, level, perk points or any of the 8 main stats.");
		bd.add("Stats/Ascension", StatsAscensionMenu, "Raise or lower each of the main stats in steps, tone/thickness/femininity, and ascension (NG+) options.");
		bd.add("Points/Gems/XP", PerksGemsEXP, "Add or remove perk points, and add gems or EXP in fixed steps.");
		bd.add("Levels", LevelDeLevel, "Add or remove levels in steps of 1/10/20/50/100.");
		bd.add("Body State", BodyStateMenu, "Adjust height, hair length, cup size, cock length, and add/remove genitals.");
		bd.add("Body Parts", curry(SceneLib.debugMenu.bodyPartEditorRoot, SoulforceCheats), "Body part editor: change any individual body part directly.");
		bd.add("Refill SF", refillSoulforce, "Fill your Soulforce to its maximum.");
		bd.add("Metamorph All", AllMetamorphOptionsUnlock, "Unlock every Metamorph option. Needs the Metamorph perk.").disableIf(!player.hasPerk(PerkLib.Metamorph));
		bd.add("Faerie Dragon", FaeDragTest2, "Give yourself the faerie dragon tail, arms and legs.");
		bd.add("Bee Stripes", FaeDragTest3, "Add chitin and bee stripes to a Bee Handmaiden. Needs the Bee Handmaiden transformation immunity.").disableIf(!player.hasPerk(PerkLib.TransformationImmunityBeeHandmaiden));
		cheatAddRisky(bd, "Wendigo TF", wendigoTrigger, "Turn into a Wendigo right now.", "This is a full transformation into a Wendigo that starts a story scene.");
		cheatAddRisky(bd, "Lich TF", MightyOrNot2, "Turn into a Lich: changes skin, face, eyes, arms, legs and hair, adds the undead lich perks, and raises corruption to 100.", "Big transformation; adds permanent undead perks and sets corruption to 100.");
		cheatAddRisky(bd, "Banshee TF", MightyOrNot13, "Turn into a Banshee: changes hair, arms, legs, aura, eyes, ears, face and skin, and adds the ghost/undead perks.", "Big transformation; adds permanent ghost/undead perks.");
		bd.add("TF Counter", modFlagsMenu, "Edit the 'times transformed' counter (used by some scenes and achievements).");
		submenu(bd, cheatFrontPage, 0, false);
	}

	// ---------- Typed amounts ----------
	/** what: Gems, XP, Level, PerkPoints, Str, Tou, Spe, Int, Wis, Lib, Sen, Cor */
	private function cheatAmountName(what:String):String {
		switch (what) {
			case "Gems": return "gems";
			case "XP": return "EXP";
			case "Level": return "level";
			case "PerkPoints": return "perk points";
			case "Str": return "Strength";
			case "Tou": return "Toughness";
			case "Spe": return "Speed";
			case "Int": return "Intelligence";
			case "Wis": return "Wisdom";
			case "Lib": return "Libido";
			case "Sen": return "Sensitivity";
			case "Cor": return "Corruption";
		}
		return what;
	}

	private function cheatCurrentAmount(what:String):Number {
		switch (what) {
			case "Gems": return player.gems;
			case "XP": return player.XP;
			case "Level": return player.level;
			case "PerkPoints": return player.perkPoints;
			case "Str": return player.strStat.core.value;
			case "Tou": return player.touStat.core.value;
			case "Spe": return player.speStat.core.value;
			case "Int": return player.intStat.core.value;
			case "Wis": return player.wisStat.core.value;
			case "Lib": return player.libStat.core.value;
			case "Sen": return Math.round(player.sens);
			case "Cor": return Math.round(player.cor);
		}
		return 0;
	}

	/** [lowest, highest] value the typed amount may have. */
	private function cheatAmountLimits(what:String):Array {
		switch (what) {
			case "Gems": return [0, 999999999];
			case "XP": return [0, 999999999];
			case "Level": return [1, CoC.instance.levelCap];
			case "PerkPoints": return [0, 99999];
			case "Sen": return [0, 1000];
			case "Cor": return [0, 100];
		}
		return [1, 100000]; // core stats; the game may cap them lower by itself
	}

	private function cheatSetAmountsMenu():void {
		ModTextInput.hide();
		clearOutput();
		outputText("<b>Set an exact amount</b>\n\nPick what to change, then type the new number.\n");
		var whats:Array = ["Gems", "XP", "Level", "PerkPoints", "Str", "Tou", "Spe", "Int", "Wis", "Lib", "Sen", "Cor"];
		for each (var w:String in whats) outputText("\n" + cheatAmountName(w) + ": " + cheatCurrentAmount(w));
		outputText("\n\n<i>(For the 8 stats this sets the base (core) value; bonuses from race, perks and items come on top.)</i>");
		menu();
		addButton(0, "Gems", cheatAskAmount, "Gems").hint("Type an exact number of gems.");
		addButton(1, "EXP", cheatAskAmount, "XP").hint("Type an exact amount of EXP.");
		addButton(2, "Level", cheatAskAmount, "Level").hint("Type the level you want. Going up gives the normal stat and perk points; going down keeps them.");
		addButton(3, "Perk Points", cheatAskAmount, "PerkPoints").hint("Type an exact number of perk points.");
		addButton(5, "Strength", cheatAskAmount, "Str").hint("Type your base Strength.");
		addButton(6, "Toughness", cheatAskAmount, "Tou").hint("Type your base Toughness.");
		addButton(7, "Speed", cheatAskAmount, "Spe").hint("Type your base Speed.");
		addButton(8, "Intelligence", cheatAskAmount, "Int").hint("Type your base Intelligence.");
		addButton(9, "Wisdom", cheatAskAmount, "Wis").hint("Type your base Wisdom.");
		addButton(10, "Libido", cheatAskAmount, "Lib").hint("Type your base Libido.");
		addButton(11, "Sensitivity", cheatAskAmount, "Sen").hint("Type your Sensitivity.");
		addButton(12, "Corruption", cheatAskAmount, "Cor").hint("Type your Corruption (0 to 100).");
		addButton(14, "Back", SoulforceCheats);
	}

	private function cheatAskAmount(what:String):void {
		var lim:Array = cheatAmountLimits(what);
		ModTextInput.show("<b>Set " + cheatAmountName(what) + "</b>\n\nCurrent: " + cheatCurrentAmount(what)
				+ "\nAllowed: " + lim[0] + " to " + lim[1] + ".",
				curry(cheatApplyAmount, what), cheatSetAmountsMenu, String(cheatCurrentAmount(what)), 12);
	}

	private function cheatApplyAmount(what:String, typed:String):void {
		clearOutput();
		var n:Number = ModTextInput.parseWholeNumber(typed);
		if (isNaN(n)) {
			outputText("\"" + typed + "\" is not a whole number, so nothing was changed.\n\nPlease type digits only, for example 5000.");
			doNext(curry(cheatAskAmount, what));
			return;
		}
		var lim:Array = cheatAmountLimits(what);
		var note:String = "";
		if (n < lim[0]) {
			n = lim[0];
			note = " (that was below the minimum, so it was raised to " + n + ")";
		}
		if (n > lim[1]) {
			n = lim[1];
			note = " (that was above the maximum, so it was lowered to " + n + ")";
		}
		switch (what) {
			case "Gems": player.gems = n; break;
			case "XP": player.XP = n; break;
			case "PerkPoints": player.perkPoints = n; break;
			case "Level":
				if (n > player.level) CoC.instance.playerInfo.levelUpMultipleTimes(n - player.level);
				else player.level = n;
				break;
			case "Str": player.strStat.core.value = n; break;
			case "Tou": player.touStat.core.value = n; break;
			case "Spe": player.speStat.core.value = n; break;
			case "Int": player.intStat.core.value = n; break;
			case "Wis": player.wisStat.core.value = n; break;
			case "Lib": player.libStat.core.value = n; break;
			case "Sen": dynStats("sen", n - player.sens); break;
			case "Cor": dynStats("cor", n - player.cor); break;
		}
		statScreenRefresh();
		outputText("<b>" + cheatAmountName(what) + "</b> set to " + n + note + ".");
		outputText("\nIt is now " + cheatCurrentAmount(what) + ".");
		doNext(cheatSetAmountsMenu);
	}

	// ---------- Section: Spawn Items ----------
	private function cheatSpawnItems():void {
		ModTextInput.hide();
		clearOutput();
		outputText("<b>Spawn Items</b>\n\nSearch any item by name, or browse the lists.");
		var bd:ButtonDataList = new ButtonDataList();
		bd.add("Search Item...", cheatItemSearch, "Type part of an item's name and pick it from the matches.");
		bd.add("Equipment", EquipmentMenu, "Spawn weapons, armor, shields, jewelry and other equipment.");
		bd.add("Other Items", NonEquipmentMenu, "Spawn consumables, transformation items, books and other non-equipment items.");
		bd.add("Materials", MaterialMenu, "Spawn crafting and building materials (ores, wood, scales, cores...).");
		bd.add("Identify All", identifyAll, "Identify every unidentified weapon you are carrying or wielding.");
		bd.add("Uncurse All", uncurseAll, "Remove curses from every cursed weapon you are carrying or wielding.");
		bd.add("Bags Expand 1", SceneLib.garden.justForTestBuildsAdjustingBagsCapacityCuzINotWannaWasteSaveUpdateForThat, "Expand the capacity of the bags you own. (No effect if you don't own any.)");
		bd.add("Bags Expand 2", SceneLib.garden.justForTestBuildsAdjustingBagsCapacityCuzINotWannaWasteSaveUpdateForThat2, "Expand the bags a 2nd time. (No effect unless you own the lowest-tier potion bag.)");
		bd.add("Mask Fragment", ConvertYourMaskFragments, "Convert one mask fragment (useable) into its consumable form. One at a time.");
		bd.add("Add Shard", cheatAddShard, "Add 1 Radiant shard.");
		bd.add("Remove Shard", cheatRemoveShard, "Remove 1 Radiant shard.");
		submenu(bd, cheatFrontPage, 0, false);
	}

	private function cheatItemSearch():void {
		ModTextInput.show("<b>Search for an item</b>\n\nType part of the item's name, for example <i>sword</i>, <i>potion</i> or <i>scale</i>. Short item codes work too.",
				cheatItemSearchResults, SoulforceCheats, cheatLastSearch, 30);
	}

	private function cheatItemSearchResults(query:String):void {
		var q:String = (query == null ? "" : query).replace(/^\s+|\s+$/g, "").toLowerCase();
		cheatLastSearch = q;
		clearOutput();
		if (q.length < 2) {
			outputText("Please type at least 2 letters to search.");
			doNext(cheatItemSearch);
			return;
		}
		var found:Array = [];
		for each (var it:ItemType in ItemType.getItemLibrary()) {
			try {
				if (it == null || it.isNothing) continue;
				var hay:String = (it.id + " " + it.shortName + " " + it.longName).toLowerCase();
				if (hay.indexOf(q) >= 0) found.push(it);
			} catch (e:Error) {
				// skip items whose name can't be read outside of normal play
			}
		}
		found.sort(function (a:ItemType, b:ItemType):int {
			var an:String = a.longName.toLowerCase(), bn:String = b.longName.toLowerCase();
			return an < bn ? -1 : (an > bn ? 1 : 0);
		});
		var total:int = found.length;
		if (found.length > 300) found.length = 300;
		if (total == 0) {
			outputText("No items match \"" + q + "\". Try a shorter or different word.");
			menu();
			addButton(0, "Search Again", cheatItemSearch);
			addButton(14, "Back", SoulforceCheats);
			return;
		}
		outputText("<b>" + total + "</b> item(s) match \"" + q + "\"" + (total > 300 ? " (showing the first 300)" : "") + ".\nHover over a button for the full name, click to receive the item.");
		var bd:ButtonDataList = new ButtonDataList();
		for each (var item:ItemType in found) {
			bd.add(item.shortName, curry(cheatTakeItem, item, q), item.longName);
		}
		submenu(bd, SoulforceCheats, 0, false, [["New Search", cheatItemSearch, "Search for something else."]]);
	}

	private function cheatTakeItem(item:ItemType, q:String):void {
		clearOutput();
		outputText("<b>(Spawned " + item.longName + ")</b>\n\n");
		inventory.takeItem(item, curry(cheatItemSearchResults, q));
	}

	// ---------- Section: Favorites ----------
	private function cheatFavorites():void {
		clearOutput();
		outputText("<b>Favorites</b>\n\nOne-click shortcuts. (Tell Claude which cheats you want here and the list can be changed.)");
		var bd:ButtonDataList = new ButtonDataList();
		for each (var fav:Array in cheatFavoritesList()) bd.add(fav[0], fav[1], fav[2]);
		submenu(bd, cheatFrontPage, 0, false);
	}

	private function cheatFavGems():void {
		clearOutput();
		player.gems += 10000;
		outputText("<b>+10,000 gems.</b> You now have " + player.gems + " gems.");
		statScreenRefresh();
		doNext(SoulforceCheats);
	}

	private function cheatFavLevel():void {
		clearOutput();
		if (player.level < CoC.instance.levelCap) {
			CoC.instance.playerInfo.levelUpMultipleTimes(1);
			outputText("<b>+1 level.</b> You are now level " + player.level + ".");
		}
		else outputText("You are already at the level cap (" + CoC.instance.levelCap + ").");
		statScreenRefresh();
		doNext(SoulforceCheats);
	}

	private function cheatFavPerkPoints():void {
		clearOutput();
		player.perkPoints += 5;
		outputText("<b>+5 perk points.</b> You now have " + player.perkPoints + ".");
		statScreenRefresh();
		doNext(SoulforceCheats);
	}

	private function cheatFavXP():void {
		clearOutput();
		player.XP += 10000;
		outputText("<b>+10,000 EXP.</b> You now have " + player.XP + " EXP.");
		statScreenRefresh();
		doNext(SoulforceCheats);
	}

	// ---------- Section: Perks & Jobs ----------
	private function cheatPerksJobs():void {
		clearOutput();
		outputText("<b>Perks &amp; Jobs</b>\n\nPerk bundles, jobs and spells.");
		var bd:ButtonDataList = new ButtonDataList();
		bd.add("Perk Pack 1", PerkGalore1, "Gives a big bundle of perks you don't have yet: kitsune, Fera's Boon, Marae's Gift, fertility/virility, Thick Skin, and many joke 'deity' perks.");
		bd.add("Perk Pack 2", PerkGalore2, "Gives a second bundle: piercing perks, womb/egg perks, venom, resistances, Demon Slayer, Misdirection, Enlightened, and every History perk.");
		cheatAddRisky(bd, "Undo Pack 2", unPerkGalore2Part, "Removes the Seer and Soul Archer prestige jobs.", "Removes perks (Prestige Job: Seer and Soul Archer).");
		bd.add("Hidden Jobs", hiddenPJ, "Gives every prestige and hidden job perk (Arcane Archer, Bard, Berserker, Necromancer, Warlock, Asura, Blood Demon, Sword Immortal and more).");
		bd.add("Learn Hexes", learnHexes, "Gives the Sorcerer and Warlock jobs, hex perks, and the hex spells (Consuming Darkness, Curse of Desire, Curse of Weeping, Life Siphon, Lifetap).");
		bd.add("Green Magic", FaeDragTest1, "Gives the green magic perks: Green Magic, Verdant Leech and Arcane Venom.").disableIf(player.hasPerk(PerkLib.ArcaneVenom));
		cheatAddRisky(bd, "Remove RP", cheatRemoveRP, "Removes the Racial Paragon perk and refunds 1 perk point. Returns you to camp.", "Removes the Racial Paragon perk.");
		submenu(bd, cheatFrontPage, 0, false);
	}

	// ---------- Section: Camp & NPCs ----------
	private function cheatCampNPCs():void {
		clearOutput();
		outputText("<b>Camp &amp; NPCs</b>\n\nCamp building and follower/story helpers.");
		outputText("\n\n" + CHEAT_RED + "Buttons marked (!) change story progress flags.</font>");
		var bd:ButtonDataList = new ButtonDataList();
		bd.add("Camp NPCs", FasterOrInstantCampNPCRecruitment, "Instantly recruit, level up or level down Ember, Isabella, Kiha, Etna and Kindra.");
		bd.add("Insta-house", instaHouse, "Instantly build your camp cabin, with a bed.");
		cheatAddRisky(bd, "Amily Re:Fit", AddJabbyShit1, "Makes Amily your follower again and resets her corruption-flipout and warning flags; also resets the rebuilt mouse town state.", "Changes Amily's story flags and the mouse town rebuild state.").disableIf(player.hasPerk(PerkLib.Soulless));
		cheatAddRisky(bd, "Xuviel Unlock", MightyOrNot, "If you have met Xuviel, adds the second Xuviel marker needed for gifts and the yuri scene in the demon lair.", "Adds a story status effect.");
		cheatAddRisky(bd, "Slave Lv Fix", MightyOrNot7, "For Stella, Sythril and Elise (only if they are followers): sets their level-up stage to 1 and their defeat counter to 0.", "Resets those followers' level progress.");
		cheatAddRisky(bd, "Chi Chi Fix", MightyOrNot4, "Sets Chi Chi's training progress back to stage 3. Only clickable when her training is past stage 3.", "Changes Chi Chi's training progress flag.").disableIf((flags[kFLAGS.CHI_CHI_SAM_TRAINING] < 3 || flags[kFLAGS.CHI_CHI_SAM_TRAINING] == 3));
		cheatAddRisky(bd, "Pearl Reset", MightyOrNot3, "Resets the Sky Poison Pearl flag to 0 so it can be found again after regaining your soul. (Unclear: the original code only enables this when that flag is already 0, so it may do nothing.)", "Changes the Sky Poison Pearl story flag.").disableIf(flags[kFLAGS.SKY_POISON_PEARL] > 0);
		submenu(bd, cheatFrontPage, 0, false);
	}

	// ---------- Section: Fights & Places ----------
	private function cheatFightsPlaces():void {
		clearOutput();
		outputText("<b>Fights &amp; Places</b>\n\nStart a test fight or visit a place.");
		var bd:ButtonDataList = new ButtonDataList();
		bd.add("Fight Enemies", enemiesMenu, "Pick an enemy or boss to test-fight (Lethice, Marae, Zetaz, Draculina and many more), plus Evangeline/Aurora level tools.");
		bd.add("Mouse Town", SceneLib.ruinedTown.enterVillage, "Visit the ruined (rebuilt) mouse town.");
		submenu(bd, cheatFrontPage, 0, false);
	}

	// ---------- Section: Toggles ----------
	private function cheatToggles():void {
		clearOutput();
		var mutReqs:Boolean = !flags[kFLAGS.EVA_MUTATIONS_BYPASS];
		var chimera:Boolean = player.hasPerk(PerkLib.ChimericalBodyUltimateStage);
		var antyDex:Boolean = player.hasPerk(PerkLib.AntyDexterity);
		var dantian:Boolean = player.hasPerk(PerkLib.DantianPhylactery);
		outputText("<b>Toggles</b>\n\nClick a button to switch it. Current settings:\n");
		outputText("\nMutation requirements: <b>" + cheatOnOff(mutReqs) + "</b>" + (mutReqs ? " (normal rules)" : " (mutations can be taken without meeting requirements)"));
		outputText("\nChimerical Body: Ultimate Stage perk: <b>" + cheatOnOff(chimera) + "</b>");
		outputText("\nAnty-Dexterity perk: <b>" + cheatOnOff(antyDex) + "</b>");
		outputText("\nDantian Phylactery perk: <b>" + cheatOnOff(dantian) + "</b>");
		var bd:ButtonDataList = new ButtonDataList();
		bd.add("Mut.Reqs: " + cheatOnOff(mutReqs), mutateReqNope, "Turns mutation requirements on or off. OFF lets you take mutations without meeting their requirements.");
		bd.add("Chimera U: " + cheatOnOff(chimera), ChimeraBodyUltimateStage, "Gives or removes the Chimerical Body: Ultimate Stage perk.");
		bd.add("Anty-Dex: " + cheatOnOff(antyDex), anTrigger, "Gives or removes the Anty-Dexterity perk.");
		bd.add("Dantian Ph: " + cheatOnOff(dantian), dantianPhylacteryTest, "Gives or removes the Dantian Phylactery perk.");
		submenu(bd, cheatFrontPage, 0, false);
	}

	// ---------- Section: Fixes ----------
	private function cheatFixes():void {
		clearOutput();
		outputText("<b>Fixes for old bugs</b>\n\n");
		outputText(CHEAT_RED + "<b>Warning:</b> these are old one-off repairs for specific broken saves, and most are probably outdated. They change perks, status effects or story flags, and may damage a save that does not have the bug. Save to a spare slot first.</font>");
		var bd:ButtonDataList = new ButtonDataList();
		bd.add("Old Bug Fixes", cheatBugfixes, "More old fixes: Tyrantia, Lily, hangover, quest bag, Zenji, Belisa, Jiangshi, golem army and clones.");
		bd.add("HP to 100", MightyOrNot5, "Sets your HP to 100 (made to test a broken 'NaN' HP bug).");
		cheatAddRisky(bd, "Fix Shards", cheatFixShards, "Recounts your Radiant shards from the quests and followers you have completed, and sets your shard count to that.", "Replaces your current Radiant shard count.");
		cheatAddRisky(bd, "Tengliu Fix", MightyOrNot6, "Swaps the misspelled 'Embodiment of Teiling' cultivation manual for the correct 'Embodiment of Tengliu' one.", "Removes and replaces a key item.");
		cheatAddRisky(bd, "Chain of Fate", NotAnAizen, "Adds the Chain of Fate status (so you don't need to go to Ignam again for testing).", "Adds a story status effect.").disableIf(player.hasStatusEffect(StatusEffects.ChainOfFate));
		cheatAddRisky(bd, "Cure DemiHollow", NotHollowed, "Cures the Demi-hollow state: removes Chain of Fate, Exanimation I and Empty Vessel, and resets face and eyes to human.", "Removes perks and status effects, and changes your face and eyes.");
		cheatAddRisky(bd, "Cure Exanim.", NotHollowed2, "Cures Exanimation II-IV (bug with Evangeline's cure): removes Exanimation III-VI, giant/titanic size, elemental affinities and Spiritual Hunger; face and eyes become human.", "Removes many perks.");
		cheatAddRisky(bd, "Exanim. Asc", MightyOrNot8, "Fixes an ascension bug for Exanimation II (resets one of its values and moves it to Exanimation III).", "Changes or removes Exanimation perks.");
		cheatAddRisky(bd, "Hollow Speed", MightyOrNot9, "Speeds up hollow evolution testing (adds 60 to the Exanimation II counter).", "Changes a perk value.");
		cheatAddRisky(bd, "Spirit Hunger", MightyOrNot11, "For Vacant and higher hollows that are missing it: gives Spiritual Hunger and removes Empty Vessel.", "Adds and removes perks.");
		cheatAddRisky(bd, "Hollow 4->5", MightyOrNot9a, "Fixes the tier 4 to tier 5 hollow evolution: lowers Exanimation III, removes Exanimation V, swaps Giant Size for Titanic Size.", "Adds and removes perks.");
		cheatAddRisky(bd, "Bone Giants", MightyOrNot12, "Fixes a negative Skeleton Giants counter (only acts if the counter is below zero).", "Changes your skeleton minion counter.");
		cheatAddRisky(bd, "SoulEat Count", MightyOrNot14, "Corrects hollow soul-eater kill counts: moves two old counters into the soul-eater counters and zeroes the old ones.", "Changes save counters.");
		cheatAddRisky(bd, "Spider Eggs", MightyOrNot15, "Only with the short-pregnancy setting: divides the drider (Belisa/Lily/Tyrantia) egg incubation timers by 5.", "Changes pregnancy timers.");
		cheatAddRisky(bd, "Jiangshi Left", fixFormerJiangshi, "After curing the Jiangshi state: removes leftover Alter Bind Scroll effects (only if you no longer have the Cursed Tag).", "Removes status effects.");
		cheatAddRisky(bd, "Test Bad End", MightyOrNot10, "Developer test of the bad-end aftermath: triggers a GAME OVER.", "This ends your current game (Game Over). Only load-from-save gets you back.");
		submenu(bd, cheatFrontPage, 0, false);
	}

	private function cheatFixClonesAndReturn():void {
		fixClones();
		outputText("Clone data cleaned up.");
		doNext(SoulforceCheats);
	}

	private function cheatBugfixes():void {
		clearOutput();
		outputText("<b>Old bug fixes</b>\n\nCheats made for fixing some rare bugs that can't be fixed with save-updates. Probably 90% of this is outdated.\n\n");
		outputText(CHEAT_RED + "Only use one if your save has that exact bug.</font>");
		var bd:ButtonDataList = new ButtonDataList();
		cheatAddRisky(bd, "Tyrantia Fix", FairyTest5, "Patches Tyrantia's corrupted legendaries unlock (sets her follower stage to 4 and the legendaries flag to 1).", "Changes Tyrantia's story flags.").disableIf(TyrantiaFollower.TyrantiaFollowerStage == 5 && TyrantiaFollower.TyraniaCorrupteedLegendaries == 0);
		cheatAddRisky(bd, "Lily Fertility", FairyTest3, "Cures Lily's infertility (resets her pregnancy counter to 0).", "Changes Lily's pregnancy state.").disableIf(DriderTown.LilyKidsPCPregnancy != 0 && LilyFollower.LilyFollowerState);
		bd.add("Cure Hangover", hangoverS4, "Removes the Hangover effect from you, if you have it.");
		bd.add("Quest Bag Fix", AddMaxBackpack2, "Gives the missing Quest Items Bag slots from the Adventurer Guild welcome/promotion package.");
		cheatAddRisky(bd, "Zenji Fix", AddMaxBackpack3, "Lover Zenji: adds the missing status effect needed for his sex scenes menu.", "Adds a story status effect.").disableIf(!player.hasStatusEffect(StatusEffects.ZenjiZList));
		cheatAddRisky(bd, "Belisa Fix", belisatest2, "Belisa confession fix: marks Belisa as having confessed.", "Changes Belisa's story flag.").disableIf(TyrantiaFollower.isLover() && BelisaFollower.BelisaFollowerStage >= 5 && BelisaFollower.BelisaEncounternum >= 5 && BelisaFollower.BelisaAffectionMeter >= 80 && !BelisaFollower.BelisaConfessed);
		cheatAddRisky(bd, "Jiangshi Fix", jiangshiBuggedItemsCleanUpCrew0, "Re-applies the Jiangshi state correctly: unequips your gear, puts on the Jiangshi curse tag and its stat effects.", "Unequips your gear and applies the Jiangshi curse. Use it only once.");
		cheatAddRisky(bd, "Golem/Asc Fix", golemArmy, "Corrects Golem Army ranks and old ascension Organ Mutation/Building Prestige perks to their newer versions.", "Removes and replaces perks.");
		cheatAddRisky(bd, "Clone Fix", cheatFixClonesAndReturn, "Clears messed-up clone data, negative levels and related outdated data.", "Removes clone status effects and negative levels.");
		submenu(bd, SoulforceCheats, 0, false);
	}

	private function cheatTesting():void {
		clearOutput();
		outputText("<b>Testing</b>\n\n");
		outputText(CHEAT_RED + "Cheats made for the developers' testing. Use only if you are sure: outdated test-cheats may break something and nobody will look into such bugs.</font>");
		var antyDex:Boolean = player.hasPerk(PerkLib.AntyDexterity);
		var dantian:Boolean = player.hasPerk(PerkLib.DantianPhylactery);
		var bd:ButtonDataList = new ButtonDataList();
		bd.add("Lily Scene", lilytest, "Starts a Lily encounter.").disableIf(!LilyFollower.LilyFollowerState);
		bd.add("Anty-Dex: " + cheatOnOff(antyDex), anTrigger, "Gives or removes the Anty-Dexterity perk.");
		cheatAddRisky(bd, "Reset Cultiv.", applyHangover, "Cripples your cultivation base to start anew: removes all soul cultivation perks, manuals and tribulation perks.", "Removes ALL your soul cultivation perks and manuals.");
		cheatAddRisky(bd, "Lust Breath", FairyTest, "Replaces the Dragon Poison Breath perk with Dragon Lust Poison Breath.", "Removes and replaces a perk.").disableIf(player.hasPerk(PerkLib.DragonPoisonBreath));
		cheatAddRisky(bd, "Rewind Eva", AddMaxBackpack5, "Rewinds Evangeline: resets her level, defeats, spells cast and item errand progress.", "Resets Evangeline's progress.").disableIf(flags[kFLAGS.EVANGELINE_LVL_UP] > 0);
		cheatAddRisky(bd, "Undo Cabin", RevertCabinProgress, "Reverts the cabin building flag back to stage 2 (for testing a bug fix).", "Undoes part of your cabin progress.");
		bd.add("Gargoyle Form", GargoyleMenu, "Become or stop being a gargoyle, and choose its body parts.");
		bd.add("Belisa Scene", belisatest3, "Starts a Belisa encounter.").disableIf(BelisaFollower.BelisaInGame && BelisaFollower.BelisaFollowerStage < 3);
		bd.add("Sens Buff Test", TestDynamicStats, "Tests timed stat buffs: adds +10 sensitivity that wears off over time.");
		bd.add("Neko Items", giveNekoItems, "Gives all new neko items from the Nekobake Inn doc.");
		bd.add("Dantian Ph: " + cheatOnOff(dantian), dantianPhylacteryTest, "Gives or removes the Dantian Phylactery perk.");
		submenu(bd, cheatFrontPage, 0, false);
	}
	// ===== MOD: Cheat menu revamp (end) =====
	
	public function MightyOrNot15():void {
		if (flags[kFLAGS.SCENEHUNTER_SHORT_PREG] > 0) {
			if (DriderTown.BelisaKidsEggsHatching > 4) DriderTown.BelisaKidsEggsHatching = Math.round(DriderTown.BelisaKidsEggsHatching / 5);
			if (DriderTown.BelisaKidsEggsHatching1 > 4) DriderTown.BelisaKidsEggsHatching1 = Math.round(DriderTown.BelisaKidsEggsHatching1 / 5);
			if (DriderTown.BelisaKidsEggsHatching2 > 4) DriderTown.BelisaKidsEggsHatching2 = Math.round(DriderTown.BelisaKidsEggsHatching2 / 5);
			if (DriderTown.LilyKidsPCEggsHatching > 4) DriderTown.LilyKidsPCEggsHatching = Math.round(DriderTown.LilyKidsPCEggsHatching / 5);
			if (DriderTown.LilyKidsPCEggsHatching1 > 4) DriderTown.LilyKidsPCEggsHatching1 = Math.round(DriderTown.LilyKidsPCEggsHatching1 / 5);
			if (DriderTown.LilyKidsPCEggsHatching2 > 4) DriderTown.LilyKidsPCEggsHatching2 = Math.round(DriderTown.LilyKidsPCEggsHatching2 / 5);
			if (DriderTown.TyrantiaKidsEggsHatching > 4) DriderTown.TyrantiaKidsEggsHatching = Math.round(DriderTown.BelisaKidsEggsHatching / 5);
			if (DriderTown.TyrantiaKidsEggsHatching1 > 4) DriderTown.TyrantiaKidsEggsHatching1 = Math.round(DriderTown.TyrantiaKidsEggsHatching1 / 5);
			if (DriderTown.TyrantiaKidsEggsHatching2 > 4) DriderTown.TyrantiaKidsEggsHatching2 = Math.round(DriderTown.TyrantiaKidsEggsHatching2 / 5);
		}
		doNext(SoulforceCheats);
	}
	
	public function MightyOrNot14():void {
		if (!player.hasStatusEffect(StatusEffects.SoulEaterCounters1)) player.createStatusEffect(StatusEffects.SoulEaterCounters1, 0, 0, 0, 0);
		if (flags[kFLAGS.ANTHILL_EXPANSION] > 0) {
			player.addStatusValue(StatusEffects.SoulEaterCounters1, 1, flags[kFLAGS.ANTHILL_EXPANSION]);
			flags[kFLAGS.ANTHILL_EXPANSION] = 0;
		}
		if (flags[kFLAGS.TAMED_11_NAME] > 0) {
			player.addStatusValue(StatusEffects.SoulEaterCounters1, 2, flags[kFLAGS.TAMED_11_NAME]);
			flags[kFLAGS.TAMED_11_NAME] = 0;
		}
		doNext(SoulforceCheats);
	}
	
	public function MightyOrNot13():void {
		transformations.HairSilky.applyEffect(false);
		player.hairColor = randomChoice(BansheeRace.BansheeHairColors);
		transformations.ArmsBanshee.applyEffect(false);
		transformations.LowerBodyBanshee.applyEffect(false);
		transformations.RearBodyGhostlyAura.applyEffect(false);
		transformations.EyesElf.applyEffect(false);
		player.eyes.colour = "pale blue";
		transformations.EarsElven.applyEffect(false);
		transformations.TongueElf.applyEffect(false);
		transformations.FaceElf.applyEffect(false);
		if (!player.hasPlainSkinOnly()) transformations.SkinPlain.applyEffect(false);
		player.skinAdj = "flawless";
		player.skinColor = randomChoice(BansheeRace.BansheeSkinColors);
		if (player.femininity < 70) player.femininity = 70;
		if (player.tone > 60) player.tone = 60;
		if (player.thickness > 50) player.thickness = 50;
		if (player.cor < 20) player.cor = 20;
		if (!player.hasPerk(PerkLib.FlawlessBody)) player.createPerk(PerkLib.FlawlessBody, 0, 0, 0, 0);
		if (!player.hasPerk(PerkLib.Incorporeality)) player.createPerk(PerkLib.Incorporeality, 0, 0, 0, 0);
		if (!player.hasPerk(PerkLib.Ethereal)) player.createPerk(PerkLib.Ethereal, 0, 0, 0, 0);
		if (!player.hasPerk(PerkLib.Undeath)) player.createPerk(PerkLib.Undeath, 0, 0, 0, 0);
		doNext(SoulforceCheats);
	}
	
	public function MightyOrNot12():void {
		if (player.hasPerk(PerkLib.BoneGiants) && player.perkv1(PerkLib.BoneGiants) < 0) SceneLib.campMakeWinions.fixinSkeletonGiants();
		doNext(SoulforceCheats);
	}
	
	public function MightyOrNot11():void {
		if (player.hasPerk(PerkLib.EmptyVessel) && player.hasPerk(PerkLib.ExanimationIII)) {
			player.createPerk(PerkLib.SpiritualHunger, 0, 0, 0, 0);
			player.removePerk(PerkLib.EmptyVessel);
		}
		doNext(SoulforceCheats);
	}
	
	public function MightyOrNot10():void {
		EventParser.gameOver(true);
		doNext(SoulforceCheats);
	}
	
	public function MightyOrNot9a():void {
		player.addPerkValue(PerkLib.ExanimationIII, 1, -1);
		player.removePerk(PerkLib.ExanimationV);
		player.createPerk(PerkLib.TitanicSize, 0, 0, 0, 0);
		player.removePerk(PerkLib.GiantSize);
		doNext(SoulforceCheats);
	}
	
	public function MightyOrNot9():void {
		if (player.hasPerk(PerkLib.ExanimationII)) player.addPerkValue(PerkLib.ExanimationII, 1, 60);
		doNext(SoulforceCheats);
	}
	
	public function MightyOrNot8():void {
		if (player.perkv4(PerkLib.ExanimationII) > 0) {
			player.setPerkValue(PerkLib.ExanimationII, 4, 0);
			if (player.hasPerk(PerkLib.ExanimationIII)) player.addPerkValue(PerkLib.ExanimationIII, 1, 1);
		}
		if (player.hasPerk(PerkLib.ExanimationII) && !player.hasPerk(PerkLib.ExanimationI)) player.removePerk(PerkLib.ExanimationII);
		doNext(SoulforceCheats);
	}
	
	public function ConvertYourMaskFragments():void {
		outputText("\n\n<b>Convert Your Mask Fragments</b>\n\n");
		if (player.hasItem(useables.MMASKFRAG, 1)) {
			player.destroyItems(useables.MMASKFRAG, 1);
			inventory.takeItem(consumables.MTMFRAG, SoulforceCheats);
		}
		else if (player.hasItem(useables.HMASKFRAG, 1)) {
			player.destroyItems(useables.HMASKFRAG, 1);
			inventory.takeItem(consumables.HM_FRAG, SoulforceCheats);
		}
		else doNext(SoulforceCheats);
	}
	
	public function NotAnAizen():void {
		outputText("\n\n<b>You been hand patted on your shoulder. Beware of the masks.</b>\n\n");
		player.createStatusEffect(StatusEffects.ChainOfFate, 0, 6, 0, 0);
		doNext(SoulforceCheats);
	}
	
	public function NotHollowed():void {
		outputText("\n\n<b>You specification was restored to default ^^</b>\n\n");
		if (player.hasStatusEffect(StatusEffects.ChainOfFate)) player.removeStatusEffect(StatusEffects.ChainOfFate);
		if (player.hasPerk(PerkLib.ExanimationI)) player.removePerk(PerkLib.ExanimationI);
		if (player.hasPerk(PerkLib.EmptyVessel)) player.removePerk(PerkLib.EmptyVessel);
		CoC.instance.transformations.FaceHuman.applyEffect(false);
		CoC.instance.transformations.EyesHuman.applyEffect(false);
		doNext(SoulforceCheats);
	}
	
	public function NotHollowed2():void {
		outputText("\n\n<b>You specification was restored to default ^^</b>\n\n");
		if (player.hasPerk(PerkLib.ExanimationIII)) player.removePerk(PerkLib.ExanimationIII);
		if (player.hasPerk(PerkLib.ExanimationIV)) player.removePerk(PerkLib.ExanimationIV);
		if (player.hasPerk(PerkLib.ExanimationV)) player.removePerk(PerkLib.ExanimationV);
		if (player.hasPerk(PerkLib.ExanimationVI)) player.removePerk(PerkLib.ExanimationVI);
		if (player.hasPerk(PerkLib.GiantSize)) player.removePerk(PerkLib.GiantSize);
		if (player.hasPerk(PerkLib.TitanicSize)) player.removePerk(PerkLib.TitanicSize);
		if (player.hasPerk(PerkLib.AcidAffinity)) player.removePerk(PerkLib.AcidAffinity);
		if (player.hasPerk(PerkLib.LightningAffinity)) player.removePerk(PerkLib.LightningAffinity);
		if (player.hasPerk(PerkLib.ColdAffinity)) player.removePerk(PerkLib.ColdAffinity);
		if (player.hasPerk(PerkLib.FireAffinity)) player.removePerk(PerkLib.FireAffinity);
		if (player.hasPerk(PerkLib.SpiritualHunger)) player.removePerk(PerkLib.SpiritualHunger);
		if (player.hasPerk(PerkLib.SoulResonance)) player.removePerk(PerkLib.EmptyVessel);
		CoC.instance.transformations.FaceHuman.applyEffect(false);
		CoC.instance.transformations.EyesHuman.applyEffect(false);
		doNext(SoulforceCheats);
	}
	
	public function MightyOrNot7():void {
		if (flags[kFLAGS.STELLA_FOLLOWER] == 1) {
			flags[kFLAGS.STELLA_LVL_UP] = 1;
			flags[kFLAGS.STELLA_DEFEATS_COUNTER] = 0;
		}
		if (flags[kFLAGS.SYTHRIL_FOLLOWER] == 1) {
			flags[kFLAGS.SYTHRIL_LVL_UP] = 1;
			flags[kFLAGS.SYTHRIL_DEFEATS_COUNTER] = 0;
		}
		if (flags[kFLAGS.ELISE_FOLLOWER] == 1) {
			flags[kFLAGS.ELISE_LVL_UP] = 1;
			flags[kFLAGS.ELISE_DEFEATS_COUNTER] = 0;
		}
		doNext(SoulforceCheats);
	}
	
	public function MightyOrNot6():void {
		if (player.hasKeyItem("Cultivation Manual: Embodiment of Teiling") >= 0) {
			player.removeKeyItem("Cultivation Manual: Embodiment of Teiling");
			player.createKeyItem("Cultivation Manual: Embodiment of Tengliu", 0, 0, 0, 0);
		}
		doNext(SoulforceCheats);
	}
	
	public function MightyOrNot5():void {
		outputText("\n\n<b>Setting HP to 100 unless your save is potentialy bugged without help.</b>\n\n");
		player.HP = 100;
		doNext(SoulforceCheats);
	}
	
	public function MightyOrNot4():void {
		flags[kFLAGS.CHI_CHI_SAM_TRAINING] = 3;
		doNext(SoulforceCheats);
	}
	
	public function MightyOrNot3():void {
		flags[kFLAGS.SKY_POISON_PEARL] = 0;
		doNext(SoulforceCheats);
	}
	
	public function MightyOrNot2():void {
		player.skinColor = randomChoice("ghostly pale", "light blue", "snow white", "ghostly white");
		CoC.instance.transformations.SkinPlain.applyEffect(false);
		CoC.instance.transformations.SkinPatternNone.applyEffect(false);
		player.skinAdj = "flawless";
		CoC.instance.transformations.FaceDemon.applyEffect(false);
		player.eyes.type = Eyes.LICH;
		CoC.instance.transformations.EyesChangeColor(["light blue"]).applyEffect(false);
		CoC.instance.transformations.EarsHuman.applyEffect(false);
		CoC.instance.transformations.HairHuman.applyEffect(false);
		player.hairColor = randomChoice("silver white", "silver", "snow white", "ghostly white");
		CoC.instance.transformations.TongueDemonic.applyEffect(false);
		CoC.instance.transformations.HornsNone.applyEffect(false);
		CoC.instance.transformations.AntennaeNone.applyEffect(false);
		player.arms.type = Arms.LICH;
		player.lowerBody = LowerBody.LICH;
		CoC.instance.transformations.WingsLevitation.applyEffect(false);
		player.createPerk(PerkLib.Phylactery, 0, 0, 0, 0);
		player.createPerk(PerkLib.UndeadLord, 1, 0, 0, 0);
		player.createPerk(PerkLib.Undeath, 1, 0, 0, 0);
		player.createPerk(PerkLib.DeathlyPower, 0, 0, 0, 0);
		player.createPerk(PerkLib.Immortality, 0, 0, 0, 0);
		player.createPerk(PerkLib.TransformationImmunity2, 10, 0, 0, 0);
		if (player.cor < 100) player.cor = 100;
		player.updateRacialAndPerkBuffs();
		CoC.instance.mainViewManager.updateCharviewIfNeeded();
		doNext(SoulforceCheats);
	}
	
	public function MightyOrNot():void {
		if (player.hasStatusEffect(StatusEffects.MeetXuviel) && !player.hasStatusEffect(StatusEffects.MeetXuviel2)) player.createStatusEffect(StatusEffects.MeetXuviel2, 0, 0, 0, 0);
		doNext(SoulforceCheats);
	}
	
	public function AddJabbyShit1():void {
		outputText("\n\n<b>Amilly have been Re:Fit'd.</b>\n\n");
		flags[kFLAGS.AMILY_CORRUPT_FLIPOUT] = 0;
		flags[kFLAGS.AMILY_FOLLOWER] = 1;
		flags[kFLAGS.AMILY_WARNING] = 0;
		RuinedTownRebuilt.RebuildState = 0;
		flags[kFLAGS.AMILY_VILLAGE_ENCOUNTERS_DISABLED] = 1;
		doNext(SoulforceCheats);
	}

	private function FaeDragTest2():void{
		clearOutput();
		player.tailType = Tail.FEY_DRACONIC;
		player.arms.type = Arms.FEY_DRACONIC;
		player.lowerBody = LowerBody.FEY_DRAGON;
		outputText("Faerie dragon bodyparts gained.");
		doNext(SoulforceCheats);
	}

	private function FaeDragTest1():void{
		clearOutput();
		if (!player.hasPerk(PerkLib.GreenMagic)) player.createPerk(PerkLib.GreenMagic, 0, 0, 0, 0);
		if (!player.hasPerk(PerkLib.VerdantLeech)) player.createPerk(PerkLib.VerdantLeech, 0, 0, 0, 0);
		if (!player.hasPerk(PerkLib.ArcaneVenom)) player.createPerk(PerkLib.ArcaneVenom, 0, 0, 0, 0);
		outputText("Green magic boosting perks gained.");
		doNext(SoulforceCheats);
	}
	
	private function FaeDragTest3():void {
		clearOutput();
		transformations.SkinPatternBeeStripes.applyEffect();
		outputText("Handmaiden chitin and bee stripes operationa...just fixed.");
		doNext(SoulforceCheats);
	}

	private function hangoverS4():void{
		clearOutput();
		if (player.statStore.hasBuff('Hangover')) {
			player.statStore.removeBuffs('Hangover');
			outputText("IVs have been inserted and fluids replenished.");
		}
		else{
			outputText("Stop messing about in the ICU and go away.");
		}
		doNext(SoulforceCheats);
	}
	
	private function identifyAll():void {
		clearOutput();
		if (player.weapon is DynamicWeapon && !(player.weapon as DynamicWeapon).identified) {
			player.setWeapon((player.weapon as DynamicWeapon).identifiedCopy() as DynamicWeapon);
			outputText("\nIdentified "+player.weapon.longName);
		}
		for (var i:int = 0; i < player.itemSlots.length; i++) {
			var item:ItemSlotClass = player.itemSlots[i];
			if (item.unlocked && item.quantity > 0) {
				if (item.itype is DynamicWeapon && !(item.itype as DynamicWeapon).identified) {
					player.itemSlots[i].setItemAndQty(
							(item.itype as DynamicWeapon).identifiedCopy(),
							item.quantity
					);
					outputText("\nIdentified "+item.itype.longName);
				}
			}
		}
		doNext(SoulforceCheats);
	}
	private function uncurseAll():void {
		clearOutput();
		if (player.weapon.cursed && player.weapon is DynamicWeapon) {
			player.setWeapon((player.weapon as DynamicWeapon).uncursedCopy() as DynamicWeapon);
			outputText("\nUncursed "+player.weapon.longName);
		}
		for (var i:int = 0; i < player.itemSlots.length; i++) {
			var item:ItemSlotClass = player.itemSlots[i];
			if (item.unlocked && item.quantity > 0 && item.itype.cursed) {
				if (item.itype is DynamicWeapon) {
					player.itemSlots[i].setItemAndQty(
							(item.itype as DynamicWeapon).uncursedCopy(),
							item.quantity
					);
					outputText("\nUncursed "+item.itype.longName);
				}
			}
		}
		doNext(SoulforceCheats);
	}
	
	private function fixFormerJiangshi():void {
		if (!player.hasPerk(PerkLib.CursedTag)) {
			if (player.hasStatusEffect(StatusEffects.AlterBindScroll1)) player.removeStatusEffect(StatusEffects.AlterBindScroll1);
			if (player.hasStatusEffect(StatusEffects.AlterBindScroll2)) player.removeStatusEffect(StatusEffects.AlterBindScroll2);
			if (player.hasStatusEffect(StatusEffects.AlterBindScroll3)) player.removeStatusEffect(StatusEffects.AlterBindScroll3);
			if (player.hasStatusEffect(StatusEffects.AlterBindScroll4)) player.removeStatusEffect(StatusEffects.AlterBindScroll4);
			if (player.hasStatusEffect(StatusEffects.AlterBindScroll5)) player.removeStatusEffect(StatusEffects.AlterBindScroll5);
			if (player.hasStatusEffect(StatusEffects.AlterBindScroll6)) player.removeStatusEffect(StatusEffects.AlterBindScroll6);
			if (player.hasStatusEffect(StatusEffects.AlterBindScroll7)) player.removeStatusEffect(StatusEffects.AlterBindScroll7);
			if (player.hasStatusEffect(StatusEffects.AlterBindScroll8)) player.removeStatusEffect(StatusEffects.AlterBindScroll8);
			if (player.hasStatusEffect(StatusEffects.AlterBindScroll9)) player.removeStatusEffect(StatusEffects.AlterBindScroll9);
			if (player.hasStatusEffect(StatusEffects.AlterBindScroll10)) player.removeStatusEffect(StatusEffects.AlterBindScroll10);
		}
		doNext(SoulforceCheats);
	}
	
	private function anTrigger():void {
		clearOutput();
		if (player.hasPerk(PerkLib.AntyDexterity)) {
			player.removePerk(PerkLib.AntyDexterity);
			outputText("Now you don't see me.\n\n<i><b>(Anty-Dexterity)</b></i>");
		}
		else {
			player.createPerk(PerkLib.AntyDexterity, 0, 0, 0, 0);
			outputText("Now you see me.\n\n<i><b>(Anty-Dexterity)</b></i>");
		}
		doNext(SoulforceCheats);
	}

	private function mutateReqNope():void{
		clearOutput();
		flags[kFLAGS.EVA_MUTATIONS_BYPASS] = !flags[kFLAGS.EVA_MUTATIONS_BYPASS];
		outputText("Mutation requirements are now " + (flags[kFLAGS.EVA_MUTATIONS_BYPASS] ? "off" : "on") + ".");
		doNext(SoulforceCheats);
	}

	private function refillSoulforce():void{
		clearOutput();
		player.soulforce = player.maxOverSoulforce();
		outputText("Soulforce filled up.");
		statScreenRefresh();
		doNext(SoulforceCheats);
	}

	private function applyHangover():void {
		if (player.hasPerk(PerkLib.JobSoulCultivator)) player.removePerk(PerkLib.JobSoulCultivator);
		if (player.hasKeyItem("Cultivation Manual: Duality") >= 0) player.removeKeyItem("Cultivation Manual: Duality");
		if (player.hasPerk(PerkLib.SoulApprentice)) player.removePerk(PerkLib.SoulApprentice);
		if (player.hasPerk(PerkLib.Dantain)) player.removePerk(PerkLib.Dantain);
		if (player.hasKeyItem("Cultivation Manual: My Dao Sticks are better than Yours") >= 0) player.removeKeyItem("Cultivation Manual: My Dao Sticks are better than Yours");
		if (player.hasPerk(PerkLib.DaoistCultivator)) player.removePerk(PerkLib.DaoistCultivator);
		if (player.hasPerk(PerkLib.DaoistApprenticeStage)) player.removePerk(PerkLib.DaoistApprenticeStage);
		if (player.hasPerk(PerkLib.DaoistWarriorStage)) player.removePerk(PerkLib.DaoistWarriorStage);
		if (player.hasPerk(PerkLib.DaoistElderStage)) player.removePerk(PerkLib.DaoistElderStage);
		if (player.hasPerk(PerkLib.DaoistOverlordStage)) player.removePerk(PerkLib.DaoistOverlordStage);
		if (player.hasKeyItem("Cultivation Manual: Body like a Coke Fiend") >= 0) player.removeKeyItem("Cultivation Manual: Body like a Coke Fiend");
		if (player.hasPerk(PerkLib.BodyCultivator)) player.removePerk(PerkLib.BodyCultivator);
		if (player.hasPerk(PerkLib.FleshBodyApprenticeStage)) player.removePerk(PerkLib.FleshBodyApprenticeStage);
		if (player.hasPerk(PerkLib.FleshBodyWarriorStage)) player.removePerk(PerkLib.FleshBodyWarriorStage);
		if (player.hasPerk(PerkLib.FleshBodyElderStage)) player.removePerk(PerkLib.FleshBodyElderStage);
		if (player.hasPerk(PerkLib.FleshBodyOverlordStage)) player.removePerk(PerkLib.FleshBodyOverlordStage);
		if (player.hasKeyItem("Cultivation Manual: Heart-shaped Eyed She-Devil") >= 0) player.removeKeyItem("Cultivation Manual: Heart-shaped Eyed She-Devil");
		if (player.hasPerk(PerkLib.SoulPersonage)) player.removePerk(PerkLib.SoulPersonage);
		if (player.hasKeyItem("'Soul Sense and You' Manual") >= 0) player.removeKeyItem("'Soul Sense and You' Manual");
		if (player.hasPerk(PerkLib.SoulSense)) player.removePerk(PerkLib.SoulSense);
		if (player.hasPerk(PerkLib.SoulWarrior)) player.removePerk(PerkLib.SoulWarrior);
		if (player.hasKeyItem("Heavenly Tribulation: Myths and Facts") >= 0) player.removeKeyItem("Heavenly Tribulation: Myths and Facts");
		if (player.hasPerk(PerkLib.HclassHeavenTribulationSurvivor)) player.removePerk(PerkLib.HclassHeavenTribulationSurvivor);
		if (player.hasPerk(PerkLib.SoulSprite)) player.removePerk(PerkLib.SoulSprite);
		if (player.hasPerk(PerkLib.SoulScholar)) player.removePerk(PerkLib.SoulScholar);
		if (player.hasPerk(PerkLib.SoulGrandmaster)) player.removePerk(PerkLib.SoulGrandmaster);
		if (player.hasKeyItem("A summary of Marethian Sects") >= 0) player.removeKeyItem("A summary of Marethian Sects");
		if (player.hasPerk(PerkLib.GclassHeavenTribulationSurvivor)) player.removePerk(PerkLib.GclassHeavenTribulationSurvivor);
		if (player.hasPerk(PerkLib.SoulElder)) player.removePerk(PerkLib.SoulElder);
		if (player.hasPerk(PerkLib.SoulExalt)) player.removePerk(PerkLib.SoulExalt);
		if (player.hasPerk(PerkLib.SoulOverlord)) player.removePerk(PerkLib.SoulOverlord);
		if (player.hasPerk(PerkLib.FclassHeavenTribulationSurvivor)) player.removePerk(PerkLib.FclassHeavenTribulationSurvivor);
		if (player.hasPerk(PerkLib.SoulTyrant)) player.removePerk(PerkLib.SoulTyrant);
		if (player.hasPerk(PerkLib.SoulKing)) player.removePerk(PerkLib.SoulKing);
		if (player.hasPerk(PerkLib.SoulEmperor)) player.removePerk(PerkLib.SoulEmperor);
		if (player.hasPerk(PerkLib.SoulAncestor)) player.removePerk(PerkLib.SoulAncestor);
		if (player.hasPerk(PerkLib.BodyTempering)) player.removePerk(PerkLib.BodyTempering);
		if (player.hasPerk(PerkLib.SoulTempering)) player.removePerk(PerkLib.SoulTempering);
		if (flags[kFLAGS.SOUL_CULTIVATION] > 0) flags[kFLAGS.SOUL_CULTIVATION] = 0;
		doNext(SoulforceCheats);
	}
	public function FairyTest4():void {
		//player.removePerk(PerkLib.);
		player.perkPoints += 1;
		doNext(SoulforceCheats);
	}
	public function FairyTest3():void {
		DriderTown.LilyKidsPCPregnancy = 0;
		doNext(SoulforceCheats);
	}
	public function FairyTest5():void {
		TyrantiaFollower.TyrantiaFollowerStage = 4;
		TyrantiaFollower.TyraniaCorrupteedLegendaries = 1;
		doNext(SoulforceCheats);
	}
	public function FairyTest():void {
		player.removePerk(PerkLib.DragonPoisonBreath);
		player.createPerk(PerkLib.DragonLustPoisonBreath, 0, 0, 0, 0);
		doNext(SoulforceCheats);
	}
	public function belisatest2():void{
		BelisaFollower.BelisaConfessed = true;
		doNext(SoulforceCheats);
	}
	public function belisatest3():void {
		if (BelisaFollower.BelisaEncounternum >= 1) SceneLib.belisa.subsequentEncounters();
		else SceneLib.belisa.firstEncounter();
	}
    public function cheatFixShards():void { //wrapper for fixShards to use it in cheat menu
		clearOutput();
        fixShards();
		doNext(SoulforceCheats);
    }
	public function giveNekoItems():void {
		outputText("\n\n<b>(Gained " + weapons.CATGLOV.longName + "!)</b>\n\n");
		outputText("\n\n<b>(Gained " + shields.NEKONOM.longName + "!)</b>\n\n");
		outputText("\n\n<b>(Gained " + armors.FCLOAK.longName + "!)</b>\n\n");
		outputText("\n\n<b>(Gained " + undergarments.BN_TOP.longName + "!)</b>\n\n");
		outputText("\n\n<b>(Gained " + undergarments.BN_SKIRT.longName + "!)</b>\n\n");
		outputText("\n\n<b>(Gained " + necklaces.CATBELL.longName + "!)</b>\n\n");
		inventory.takeItem(weapons.CATGLOV, curry(NonEquipmentMenu, 2));
		inventory.takeItem(shields.NEKONOM, curry(NonEquipmentMenu, 2));
		inventory.takeItem(armors.FCLOAK, curry(NonEquipmentMenu, 2));
		inventory.takeItem(undergarments.BN_TOP, curry(NonEquipmentMenu, 2));
		inventory.takeItem(undergarments.BN_SKIRT, curry(NonEquipmentMenu, 2));
		inventory.takeItem(necklaces.CATBELL, curry(NonEquipmentMenu, 2));
	}
	public function dantianPhylacteryTest():void {
		if (player.hasPerk(PerkLib.DantianPhylactery)) player.removePerk(PerkLib.DantianPhylactery);
		else player.createPerk(PerkLib.DantianPhylactery,0,0,0,0);
		doNext(SoulforceCheats);
	}
	public function fixShards():void {
		var cnt:int = 0;
		player.removeKeyItem("Radiant shard");
		outputText("Received shards for: ");
		if (flags[kFLAGS.AYANE_FOLLOWER] == 2) {
			++cnt;
			outputText("\nP.Ayane");
		}
		if (flags[kFLAGS.AMILY_FOLLOWER] == 1) {
			++cnt;
			outputText("\nP.Amily");
		}
		if (flags[kFLAGS.AMILY_FOLLOWER] == 2) {
			++cnt;
			outputText("\nC.Amily");
		}
		if (DivaScene.instance.status == -1) {
			++cnt;
			outputText("\nDiva");
		}
		if (flags[kFLAGS.ELECTRA_FOLLOWER] == 2) {
			++cnt;
			outputText("\nElectra");
		}
		if (flags[kFLAGS.ETNA_FOLLOWER] == 2) {
			++cnt;
			outputText("\nEtna");
		}
		if (flags[kFLAGS.KIHA_FOLLOWER] == 1) {
			++cnt;
			outputText("\nKiha");
		}
		if (flags[kFLAGS.CERAPH_FOLLOWER_PIERCING] == 1 || flags[kFLAGS.CERAPH_FOLLOWER_CARRY] == 1) {
			++cnt;
			outputText("\nCeraph");
		}
		if (flags[kFLAGS.VAPULA_FOLLOWER] == 1) {
			++cnt;
			outputText("\nVapula");
		}
		if (cnt) {
			outputText("\nReceived " + cnt + " shards.");
			cheatAddShard(cnt);
		}
		else
			outputText("\nNo shards, go complete quests :(");
	}
	public function fixShards2nd():void {
		var cnt2:int = 0;
		outputText("Received shards for: ");
		if (flags[kFLAGS.ARIAN_FOLLOWER] == 1) {
			++cnt2;
			outputText("\nArian");
		}
		if (BelisaFollower.BelisaInCamp) {
			++cnt2;
			outputText("\nBelisa");
		}
		if (flags[kFLAGS.CEANI_FOLLOWER] > 0) {
			++cnt2;
			outputText("\nCeani");
		}
		if (flags[kFLAGS.CHI_CHI_FOLLOWER] > 2 && flags[kFLAGS.CHI_CHI_FOLLOWER] != 5) {
			++cnt2;
			outputText("\nChi Chi");
		}
		if (flags[kFLAGS.NADIA_FOLLOWER] >= 6) {
			++cnt2;
			outputText("\nNadia");
		}
		if (flags[kFLAGS.IZMA_FOLLOWER_STATUS] == 1) {
			++cnt2;
			outputText("\nIzma");
		}
		if (LilyFollower.LilyFollowerState) {
			++cnt2;
			outputText("\nLily");
		}
		if (player.hasStatusEffect(StatusEffects.CampMarble)) {
			++cnt2;
			outputText("\nMarble");
		}
		if (flags[kFLAGS.ANT_WAIFU] > 0) {
			++cnt2;
			outputText("\nPhylla");
		}
		if (flags[kFLAGS.SAMIRAH_FOLLOWER] > 9) {
			++cnt2;
			outputText("\nSamirah");
		}
		if (TyrantiaFollower.isLover()) {
			++cnt2;
			outputText("\nTyrantia");
		}
		if (flags[kFLAGS.PATCHOULI_FOLLOWER] >= 5) {
			++cnt2;
			outputText("\nPatchouli");
		}
		if (flags[kFLAGS.AURORA_LVL] >= 1) {
			++cnt2;
			outputText("\nAurora");
		}
		if (flags[kFLAGS.DINAH_LVL_UP] >= 1) {
			++cnt2;
			outputText("\nDinah");
		}
		if (flags[kFLAGS.EMBER_HATCHED] > 0) {
			++cnt2;
			outputText("\nEmber");
		}
		if (EvangelineFollower.EvangelineFollowerStage >= 1) {
			++cnt2;
			outputText("\nEvangeline");
		}
		if (flags[kFLAGS.LUNA_FOLLOWER] >= 4) {
			++cnt2;
			outputText("\nLuna");
		}
		if (flags[kFLAGS.KINDRA_FOLLOWER] >= 1) {
			++cnt2;
			outputText("\nKindra");
		}
		if (flags[kFLAGS.KONSTANTIN_FOLLOWER] >= 2) {
			++cnt2;
			outputText("\nKonstantin");
		}
		if (flags[kFLAGS.MICHIKO_FOLLOWER] >= 1) {
			++cnt2;
			outputText("\nMichiko");
		}
		if (flags[kFLAGS.SIDONIE_FOLLOWER] >= 1) {
			++cnt2;
			outputText("\nSidonie");
		}
		if (flags[kFLAGS.SIEGWEIRD_FOLLOWER] > 3) {
			++cnt2;
			outputText("\nSiegweird");
		}
		if (cnt2) {
			outputText("\nReceived " + cnt2 + " shards.");
			if (player.hasKeyItem("Radiant shard") >= 0)
				player.addKeyValue("Radiant shard", 1, cnt2);
			else
				player.createKeyItem("Radiant shard", cnt2, 0, 0, 0);
			outputText("\n\n<b>You currently have "+ player.keyItemvX("Radiant shard", 1) + " radiant shards.</b>");
		}
		else
			outputText("\nNo shards, go complete quests :(");
	}
	public function cheatRemoveRP():void {
		clearOutput();
		if (player.removePerk(PerkLib.RacialParagon)) {
			++player.perkPoints;
			outputText("Done!");
		}
		else
			outputText("No such perk.");
		doNext(camp.doCamp);
	}
	public function cheatRemoveShard():void {
		if(player.keyItemvX("Radiant shard", 1) == 1)
			player.removeKeyItem("Radiant shard");
		else
			player.addKeyValue("Radiant shard", 1, -1);
		outputText("\n\n<b>You currently have "+ player.keyItemvX("Radiant shard", 1) +" radiant shards.</b>");
		doNext(SoulforceCheats);
	}
	public function cheatAddShard(cnt:int = 1):void {
		if (player.hasKeyItem("Radiant shard") >= 0)
			player.addKeyValue("Radiant shard", 1, cnt);
		else
			player.createKeyItem("Radiant shard", cnt, 0, 0, 0);
		outputText("\n\n<b>You currently have "+ player.keyItemvX("Radiant shard", 1) + " radiant shards.</b>");
		doNext(SoulforceCheats);
	}
	private function jiangshiBuggedItemsCleanUpCrew0():void {
		if (!player.weapon.isNothing) {
			if (flags[kFLAGS.AETHER_DEXTER_TWIN_AT_CAMP] == 2) {
				flags[kFLAGS.AETHER_DEXTER_TWIN_AT_CAMP] = 1;
				player.unequipWeapon(false,true);
				jiangshiBuggedItemsCleanUpCrew1();
			}
			else inventory.takeItem(player.unequipWeapon(false,true), jiangshiBuggedItemsCleanUpCrew1);
		}
		else doNext(jiangshiBuggedItemsCleanUpCrew1);
	}
	private function jiangshiBuggedItemsCleanUpCrew1():void {
		if (!player.weaponRange.isNothing) inventory.takeItem(player.unequipWeaponRange(false,true), jiangshiBuggedItemsCleanUpCrew2);
		else doNext(jiangshiBuggedItemsCleanUpCrew2);
	}
	private function jiangshiBuggedItemsCleanUpCrew2():void {
		if (!player.shield.isNothing) {
			if (flags[kFLAGS.AETHER_SINISTER_TWIN_AT_CAMP] == 2) {
				flags[kFLAGS.AETHER_SINISTER_TWIN_AT_CAMP] = 1;
				player.unequipShield(false,true);
				jiangshiBuggedItemsCleanUpCrew3();
			}
			else inventory.takeItem(player.unequipShield(false,true), jiangshiBuggedItemsCleanUpCrew3);
		}
		else doNext(jiangshiBuggedItemsCleanUpCrew3);
	}
	private function jiangshiBuggedItemsCleanUpCrew3():void {
		if (!player.armor.isNothing) {
			inventory.takeItem(player.setArmor(armors.TRADITC,false,true), jiangshiBuggedItemsCleanUpCrew4);
		}
		else doNext(jiangshiBuggedItemsCleanUpCrew4);
	}
	private function jiangshiBuggedItemsCleanUpCrew4():void {
		if (!player.lowerGarment.isNothing) {
			inventory.takeItem(player.unequipUnderBottom(false,true), jiangshiBuggedItemsCleanUpCrew5);
		}
		else doNext(jiangshiBuggedItemsCleanUpCrew5);
	}
	private function jiangshiBuggedItemsCleanUpCrew5():void {
		if (!player.upperGarment.isNothing) {
			inventory.takeItem(player.unequipUnderTop(false,true), jiangshiBuggedItemsCleanUpCrew6);
		}
		else doNext(jiangshiBuggedItemsCleanUpCrew6);
	}
	private function jiangshiBuggedItemsCleanUpCrew6():void {
		if (!player.headJewelry.isNothing) flags[kFLAGS.PLAYER_DISARMED_HEAD_ACCESORY_ID] = player.headJewelry.id;
		player.setHeadJewelry(headjewelries.JIANGCT, false, true);
		player.statStore.replaceBuffObject({'str.mult':0.2,'tou.mult':0.2,'lib.mult':0.2,'sens':80}, 'Jiangshi Curse Tag', { text: 'Jiangshi Curse Tag' });
		doNext(SoulforceCheats);
	}
	public function golemArmy():void {
		outputText("\n\nFix completed");
		if (player.hasPerk(PerkLib.GolemArmyLieutenant) && !player.hasPerk(PerkLib.GolemArmyJuniorLieutenant)) {
			if (player.hasPerk(PerkLib.GolemArmyLieutenant)) {
				player.removePerk(PerkLib.GolemArmyLieutenant);
				player.createPerk(PerkLib.GolemArmyJuniorLieutenant,0,0,0,0);
			}
			if (player.hasPerk(PerkLib.GolemArmyCaptain)) {
				player.removePerk(PerkLib.GolemArmyCaptain);
				player.createPerk(PerkLib.GolemArmyLieutenant,0,0,0,0);
			}
			if (player.hasPerk(PerkLib.GolemArmyMajor)) {
				player.removePerk(PerkLib.GolemArmyMajor);
				player.createPerk(PerkLib.GolemArmyCaptain,0,0,0,0);
			}
			if (player.hasPerk(PerkLib.GolemArmyColonel)) {
				player.removePerk(PerkLib.GolemArmyColonel);
				player.createPerk(PerkLib.GolemArmyMajor,0,0,0,0);
			}
			if (player.hasPerk(PerkLib.GolemArmyGeneral)) {
				player.removePerk(PerkLib.GolemArmyGeneral);
				player.createPerk(PerkLib.GolemArmyLieutenantColonel,0,0,0,0);
			}
		}
		if (player.hasPerk(PerkLib.AscensionAdditionalOrganMutation01)) {
			if (player.hasPerk(PerkLib.AscensionAdditionalOrganMutationX)) player.setPerkValue(PerkLib.AscensionAdditionalOrganMutationX, 1,1);
			else player.createPerk(PerkLib.AscensionAdditionalOrganMutationX, 1, 0, 0, 1);
			player.removePerk(PerkLib.AscensionAdditionalOrganMutation01);
		}
		if (player.hasPerk(PerkLib.AscensionAdditionalOrganMutation02)) {
			if (player.hasPerk(PerkLib.AscensionAdditionalOrganMutationX)) player.setPerkValue(PerkLib.AscensionAdditionalOrganMutationX, 1,2);
			else player.createPerk(PerkLib.AscensionAdditionalOrganMutationX,2,0,0,1);
			player.removePerk(PerkLib.AscensionAdditionalOrganMutation02);
		}
		if (player.hasPerk(PerkLib.AscensionAdditionalOrganMutation03)){
			if (player.hasPerk(PerkLib.AscensionAdditionalOrganMutationX)) player.setPerkValue(PerkLib.AscensionAdditionalOrganMutationX, 1,3);
			else player.createPerk(PerkLib.AscensionAdditionalOrganMutationX,3,0,0,1);
			player.removePerk(PerkLib.AscensionAdditionalOrganMutation03);
		}
		if (player.hasPerk(PerkLib.AscensionAdditionalOrganMutation04)){
			if (player.hasPerk(PerkLib.AscensionAdditionalOrganMutationX)) player.setPerkValue(PerkLib.AscensionAdditionalOrganMutationX, 1,4);
			else player.createPerk(PerkLib.AscensionAdditionalOrganMutationX,4,0,0,1);
			player.removePerk(PerkLib.AscensionAdditionalOrganMutation04);
		}
		if (player.hasPerk(PerkLib.AscensionBuildingPrestige01)) {
			if (player.hasPerk(PerkLib.AscensionBuildingPrestigeX)) player.setPerkValue(PerkLib.AscensionBuildingPrestigeX, 1,1);
			else player.createPerk(PerkLib.AscensionBuildingPrestigeX, 1, 0, 0, 1);
			player.removePerk(PerkLib.AscensionBuildingPrestige01);
		}
		if (player.hasPerk(PerkLib.AscensionBuildingPrestige02)) {
			if (player.hasPerk(PerkLib.AscensionBuildingPrestigeX)) player.setPerkValue(PerkLib.AscensionBuildingPrestigeX, 1,2);
			else player.createPerk(PerkLib.AscensionBuildingPrestigeX,2,0,0,1);
			player.removePerk(PerkLib.AscensionBuildingPrestige02);
		}
		if (player.hasPerk(PerkLib.AscensionBuildingPrestige03)){
			if (player.hasPerk(PerkLib.AscensionBuildingPrestigeX)) player.setPerkValue(PerkLib.AscensionBuildingPrestigeX, 1,3);
			else player.createPerk(PerkLib.AscensionBuildingPrestigeX,3,0,0,1);
			player.removePerk(PerkLib.AscensionBuildingPrestige03);
		}
		if (player.hasPerk(PerkLib.AscensionBuildingPrestige04)){
			if (player.hasPerk(PerkLib.AscensionBuildingPrestigeX)) player.setPerkValue(PerkLib.AscensionBuildingPrestigeX, 1,4);
			else player.createPerk(PerkLib.AscensionBuildingPrestigeX,4,0,0,1);
			player.removePerk(PerkLib.AscensionBuildingPrestige04);
		}
		if (player.hasPerk(PerkLib.AscensionBuildingPrestige05)) {
			if (player.hasPerk(PerkLib.AscensionBuildingPrestigeX)) player.setPerkValue(PerkLib.AscensionBuildingPrestigeX, 1,5);
			else player.createPerk(PerkLib.AscensionBuildingPrestigeX, 5, 0, 0, 1);
			player.removePerk(PerkLib.AscensionBuildingPrestige05);
		}
		if (player.hasPerk(PerkLib.AscensionBuildingPrestige06)) {
			if (player.hasPerk(PerkLib.AscensionBuildingPrestigeX)) player.setPerkValue(PerkLib.AscensionBuildingPrestigeX, 1,6);
			else player.createPerk(PerkLib.AscensionBuildingPrestigeX,6,0,0,1);
			player.removePerk(PerkLib.AscensionBuildingPrestige06);
		}
		if (flags[kFLAGS.CHRISTMAS_TREE_LEVEL] > 0) flags[kFLAGS.CHRISTMAS_TREE_LEVEL]++;
		doNext(SoulforceCheats);
	}
	public function fixClones():void {
		if (camp.gcc(true)) player.removeStatusEffect(StatusEffects.PCClone)
		if (player.hasStatusEffect(StatusEffects.NegativeLevel)) {
			player.removeStatusEffect(StatusEffects.NegativeLevel);
		}
		if (player.negativeLevel > 0) player.negativeLevel = 0;
		if (player.hasStatusEffect(StatusEffects.PCClone1st)) player.removeStatusEffect(StatusEffects.PCClone1st);
		if (player.hasStatusEffect(StatusEffects.PCClone2nd)) player.removeStatusEffect(StatusEffects.PCClone2nd);
		if (player.hasStatusEffect(StatusEffects.PCClone3rd)) player.removeStatusEffect(StatusEffects.PCClone3rd);
		if (player.hasStatusEffect(StatusEffects.PCClone4th)) player.removeStatusEffect(StatusEffects.PCClone4th);		
	}	
	public function hiddenPJ():void {
		outputText("\n\nA11 th4t H1dd3n Prestige is Y0urs to T4ke!!!");
		if (!player.hasPerk(PerkLib.PrestigeJobArcaneArcher)) player.createPerk(PerkLib.PrestigeJobArcaneArcher, 0, 0, 0, 0);
		if (!player.hasPerk(PerkLib.PrestigeJobArchpriest)) player.createPerk(PerkLib.PrestigeJobArchpriest, 0, 0, 0, 0);
		if (!player.hasPerk(PerkLib.PrestigeJobBard)) player.createPerk(PerkLib.PrestigeJobBard, 0, 0, 0, 0);
		if (!player.hasPerk(PerkLib.PrestigeJobBerserker)) player.createPerk(PerkLib.PrestigeJobBerserker, 0, 0, 0, 0);
		if (!player.hasPerk(PerkLib.PrestigeJobDreadnought)) player.createPerk(PerkLib.PrestigeJobDreadnought, 0, 0, 0, 0);
		if (!player.hasPerk(PerkLib.PrestigeJobDruid)) player.createPerk(PerkLib.PrestigeJobDruid, 0, 0, 0, 0);
		if (!player.hasPerk(PerkLib.PrestigeJobNecromancer)) player.createPerk(PerkLib.PrestigeJobNecromancer, 0, 0, 0, 0);
		if (!player.hasPerk(PerkLib.PrestigeJobSentinel)) player.createPerk(PerkLib.PrestigeJobSentinel, 0, 0, 0, 0);
		if (!player.hasPerk(PerkLib.PrestigeJobSoulArtMaster)) player.createPerk(PerkLib.PrestigeJobSoulArtMaster, 0, 0, 0, 0);
		if (!player.hasPerk(PerkLib.PrestigeJobSpellKnight)) player.createPerk(PerkLib.PrestigeJobSpellKnight, 0, 0, 0, 0);
		if (!player.hasPerk(PerkLib.PrestigeJobStalker)) player.createPerk(PerkLib.PrestigeJobStalker, 0, 0, 0, 0);
		if (!player.hasPerk(PerkLib.PrestigeJobTempest)) player.createPerk(PerkLib.PrestigeJobTempest, 0, 0, 0, 0);
		if (!player.hasPerk(PerkLib.PrestigeJobWarlock)) player.createPerk(PerkLib.PrestigeJobWarlock, 0, 0, 0, 0);
		if (!player.hasPerk(PerkLib.HiddenJobAsura)) player.createPerk(PerkLib.HiddenJobAsura, 0, 0, 0, 0);
		if (!player.hasPerk(PerkLib.HiddenJobBloodDemon)) player.createPerk(PerkLib.HiddenJobBloodDemon, 0, 0, 0, 0);
		if (!player.hasPerk(PerkLib.PrestigeJobGreySage)) player.createPerk(PerkLib.PrestigeJobGreySage, 0, 0, 0, 0);
		if (!player.hasPerk(PerkLib.HiddenJobSwordImmortal)) player.createPerk(PerkLib.HiddenJobSwordImmortal, 0, 0, 0, 0);
		doNext(SoulforceCheats);
	}
	public function learnHexes():void {
		if (!player.hasPerk(PerkLib.JobSorcerer)) player.createPerk(PerkLib.JobSorcerer, 0, 0, 0, 0);
		player.createPerk(PerkLib.PrestigeJobWarlock, 0, 0, 0, 0);
		player.createPerk(PerkLib.HexKnowledge, 0, 0, 0, 0);
		player.createPerk(PerkLib.DarkRitual, 0, 0, 0, 0);
		player.createStatusEffect(StatusEffects.KnowsConsumingDarkness, 0, 0, 0, 0);
		player.createStatusEffect(StatusEffects.KnowsCurseOfDesire, 0, 0, 0, 0);
		player.createStatusEffect(StatusEffects.KnowsCurseOfWeeping, 0, 0, 0, 0);
		player.createStatusEffect(StatusEffects.KnowsLifeSiphon, 0, 0, 0, 0);
		player.createStatusEffect(StatusEffects.KnowsLifetap, 0, 0, 0, 0);
		doNext(SoulforceCheats);
	}
	public function instaHouse():void {
		flags[kFLAGS.CAMP_BUILT_CABIN] = 1;
		flags[kFLAGS.CAMP_CABIN_FURNITURE_BED] = 1;
		doNext(SoulforceCheats);
	}
	public function AddMaxBackpack2():void {
		if (AdventurerGuild.playerGuildLevel > AdventurerGuild.RANK_COPPER && AdventurerGuild.lootBag.SlotCaps[0] < 10) {
			AdventurerGuild.unlockSlotsForRank(AdventurerGuild.RANK_IRON, 10);
		}
		if (AdventurerGuild.playerGuildLevel > AdventurerGuild.RANK_COPPER && AdventurerGuild.lootBag.SlotCaps[2] < 10) {
			AdventurerGuild.unlockSlotsForRank(AdventurerGuild.RANK_COPPER, 10);
			AdventurerGuild.unlockSlotsForRank(AdventurerGuild.RANK_IRON, 10);
		}
		doNext(SoulforceCheats);
	}
	public function AddMaxBackpack3():void {
		player.createStatusEffect(StatusEffects.ZenjiZList, 0, 0, 0, 0);
		doNext(SoulforceCheats);
	}
	public function wendigoTrigger():void {
		if (player.hasStatusEffect(StatusEffects.WendigoPsychosis)) SceneLib.glacialRift.wendigoScene.becomeWendigo();
		else {
			player.createStatusEffect(StatusEffects.WendigoPsychosis, 3, 0, 0, 0);
			SceneLib.glacialRift.wendigoScene.becomeWendigo();
		}
	}
	public function AddMaxBackpack5():void {
		if (flags[kFLAGS.EVANGELINE_LVL_UP] > 0) flags[kFLAGS.EVANGELINE_LVL_UP] = 0;
		if (flags[kFLAGS.EVANGELINE_DEFEATS_COUNTER] > 0) flags[kFLAGS.EVANGELINE_DEFEATS_COUNTER] = 0;
		if (flags[kFLAGS.EVANGELINE_SPELLS_CASTED] > 0) flags[kFLAGS.EVANGELINE_SPELLS_CASTED] = 0;
		if (flags[kFLAGS.EVANGELINE_WENT_OUT_FOR_THE_ITEMS] > 0) flags[kFLAGS.EVANGELINE_WENT_OUT_FOR_THE_ITEMS] = 0;
		if (flags[kFLAGS.EVANGELINE_02330] > 0) flags[kFLAGS.EVANGELINE_02330] = 0;
		if (flags[kFLAGS.EVANGELINE_02331] > 0) flags[kFLAGS.EVANGELINE_02331] = 0;
		if (flags[kFLAGS.EVANGELINE_02332] > 0) flags[kFLAGS.EVANGELINE_02332] = 0;
		if (flags[kFLAGS.EVANGELINE_02333] > 0) flags[kFLAGS.EVANGELINE_02333] = 0;
		outputText("Rewind Evangeline ^^");
		doNext(SoulforceCheats);
	}
	public function TestDynamicStats():void {
		player.statStore.addBuff('sens',+10,'tag',{text:'Debug buff!', rate: Buff.RATE_HOURS, tick: 1});
		statScreenRefresh();
		trace("Stop for debugging");
		doNext(SoulforceCheats);
	}
	public function FightAria():void {
		clearOutput();
		outputText("Entering battle with Melkie! Enjoy ^^");
		startCombat(new Aria());
	}
	public function FightLethice():void {
		clearOutput();
		outputText("Entering battle with Lethice! Enjoy ^^");
		startCombat(new Lethice());
	}
	public function FightGalia():void {
		clearOutput();
		outputText("Entering battle with Galia! Enjoy ^^");
		startCombat(new Galia());
	}
	public function FightChaosChimera():void {
		clearOutput();
		outputText("Entering battle with Chaos Chimera! Enjoy ^^");
		startCombat(new ChaosChimera());
	}
	public function ChimeraBodyUltimateStage():void {
		if (player.hasPerk(PerkLib.ChimericalBodyUltimateStage)) {
			player.removePerk(PerkLib.ChimericalBodyUltimateStage);
			outputText("\n\n<b>(Lost Perk: Chimerical Body: Ultimate Stage!)</b>");
		}
		else {
			player.createPerk(PerkLib.ChimericalBodyUltimateStage, 0, 0, 0, 0);
			outputText("\n\n<b>(Gained Perk: Chimerical Body: Ultimate Stage!)</b>");
		}
		doNext(SoulforceCheats);
	}
	public function AllMetamorphOptionsUnlock():void {
		for each (var raceMem: * in RaceMem.Memories) {
			Metamorph.GeneticMemoryStorage[raceMem.id] = true;
		}
		for each (var hairMem: * in HairMem.Memories) {
			Metamorph.GeneticMemoryStorage[hairMem.id] = true;
		}
		for each (var faceMem: * in FaceMem.Memories) {
			Metamorph.GeneticMemoryStorage[faceMem.id] = true;
		}
		for each (var eyesMem: * in EyesMem.Memories) {
			Metamorph.GeneticMemoryStorage[eyesMem.id] = true;
		}
		for each (var earsMem: * in EarsMem.Memories) {
			Metamorph.GeneticMemoryStorage[earsMem.id] = true;
		}
		for each (var armsMem: * in ArmsMem.Memories) {
			Metamorph.GeneticMemoryStorage[armsMem.id] = true;
		}
		for each (var hornsMem: * in HornsMem.Memories) {
			Metamorph.GeneticMemoryStorage[hornsMem.id] = true;
		}
		for each (var skinMem: * in SkinMem.Memories) {
			Metamorph.GeneticMemoryStorage[skinMem.id] = true;
		}
		for each (var skinPatternMem: * in SkinPatternMem.Memories) {
			Metamorph.GeneticMemoryStorage[skinPatternMem.id] = true;
		}
		for each (var tongueMem: * in TongueMem.Memories) {
			Metamorph.GeneticMemoryStorage[tongueMem.id] = true;
		}
		for each (var wingsMem: * in WingsMem.Memories) {
			Metamorph.GeneticMemoryStorage[wingsMem.id] = true;
		}
		for each (var antennaeMem: * in AntennaeMem.Memories) {
			Metamorph.GeneticMemoryStorage[antennaeMem.id] = true;
		}
		for each (var gillsMem: * in GillsMem.Memories) {
			Metamorph.GeneticMemoryStorage[gillsMem.id] = true;
		}
		for each (var rearBodyMem: * in RearBodyMem.Memories) {
			Metamorph.GeneticMemoryStorage[rearBodyMem.id] = true;
		}
		for each (var lowerBodyMem: * in LowerBodyMem.Memories) {
			Metamorph.GeneticMemoryStorage[lowerBodyMem.id] = true;
		}
		for each (var tailMem: * in TailMem.Memories) {
			Metamorph.GeneticMemoryStorage[tailMem.id] = true;
		}
		for each (var cockMem: * in CockMem.Memories) {
			Metamorph.GeneticMemoryStorage[cockMem.id] = true;
		}
		for each (var cockCountMem: * in CockCountMem.Memories) {
			Metamorph.GeneticMemoryStorage[cockCountMem.id] = true;
		}
		for each (var vaginaMem: * in VaginaMem.Memories) {
			Metamorph.GeneticMemoryStorage[vaginaMem.id] = true;
		}
		for each (var vaginaCountMem: * in VaginaCountMem.Memories) {
			//Filter out vagina after 1 //TODO:multiVag support? Will this break if 2nd vag unlocked?
			if (vaginaCountMem.id == "One Vagina")
				Metamorph.GeneticMemoryStorage["One Vagina"] = true;
		}
		for each (var ballsMem: * in BallsMem.Memories) {
			Metamorph.GeneticMemoryStorage[ballsMem.id] = true;
		}
		for each (var breastMem: * in BreastMem.Memories) {
			Metamorph.GeneticMemoryStorage[breastMem.id] = true;
		}
		for each (var specialMem: * in SpecialsMem.Memories) {
			Metamorph.GeneticMemoryStorage[specialMem.id] = true;
		}
		Metamorph.GeneticMemoryStorage["Taur Lower Body"] = true;
		clearOutput();
		outputText("All metamorph options unlocked.");
		doNext(SoulforceCheats);
	}
	public function PerkGalore1():void {
		if (!player.hasPerk(PerkLib.CorruptedKitsune)) {
			player.createPerk(PerkLib.CorruptedKitsune, 0, 0, 0, 0);
			outputText("\n\n<b>(Gained Perk: Corrupted Kitsune!)</b>");
		}
		if (!player.hasPerk(PerkLib.CorruptedNinetails)) {
			player.createPerk(PerkLib.CorruptedNinetails, 0, 0, 0, 0);
			outputText("\n\n<b>(Gained Perk: Corrupted Ninetails!)</b>");
		}
		if (!player.hasPerk(PerkLib.EnlightenedKitsune)) {
			player.createPerk(PerkLib.EnlightenedKitsune, 0, 0, 0, 0);
			outputText("\n\n<b>(Gained Perk: Enlightened Kitsune!)</b>");
		}
		if (!player.hasPerk(PerkLib.EnlightenedNinetails)) {
			player.createPerk(PerkLib.EnlightenedNinetails, 0, 0, 0, 0);
			outputText("\n\n<b>(Gained Perk: Enlightened Ninetails!)</b>");
		}
		if (!player.hasPerk(PerkLib.FerasBoonAlpha)) {
			player.createPerk(PerkLib.FerasBoonAlpha, 0, 0, 0, 0);
			outputText("\n\n<b>(Gained Perk: Feras Boon Alpha!)</b>");
		}
		if (!player.hasPerk(PerkLib.FerasBoonBreedingBitch)) {
			player.createPerk(PerkLib.FerasBoonBreedingBitch, 0, 0, 0, 0);
			outputText("\n\n<b>(Gained Perk: Feras Boon Breeding Bitch!)</b>");
		}
		if (!player.hasPerk(PerkLib.FerasBoonMilkingTwat)) {
			player.createPerk(PerkLib.FerasBoonMilkingTwat, 0, 0, 0, 0);
			outputText("\n\n<b>(Gained Perk: Feras Boon Milking Twat!)</b>");
		}
		if (!player.hasPerk(PerkLib.FerasBoonSeeder)) {
			player.createPerk(PerkLib.FerasBoonSeeder, 0, 0, 0, 0);
			outputText("\n\n<b>(Gained Perk: Feras Boon Seeder!)</b>");
		}
		if (!player.hasPerk(PerkLib.FireLord)) {
			player.createPerk(PerkLib.FireLord, 0, 0, 0, 0);
			outputText("\n\n<b>(Gained Perk: FireLord!)</b>");
		}
		if (!player.hasPerk(PerkLib.Hellfire)) {
			player.createPerk(PerkLib.Hellfire, 0, 0, 0, 0);
			outputText("\n\n<b>(Gained Perk: Hellfire!)</b>");
		}
		if (!player.hasPerk(PerkLib.MagicalFertility)) {
			player.createPerk(PerkLib.MagicalFertility, 0, 0, 0, 0);
			outputText("\n\n<b>(Gained Perk: Magical Fertility!)</b>");
		}
		if (!player.hasPerk(PerkLib.MagicalVirility)) {
			player.createPerk(PerkLib.MagicalVirility, 0, 0, 0, 0);
			outputText("\n\n<b>(Gained Perk: Magical Virility!)</b>");
		}
		if (!player.hasPerk(PerkLib.MaraesGiftButtslut)) {
			player.createPerk(PerkLib.MaraesGiftButtslut, 0, 0, 0, 0);
			outputText("\n\n<b>(Gained Perk: Maraes Gift Buttslut!)</b>");
		}
		if (!player.hasPerk(PerkLib.MaraesGiftFertility)) {
			player.createPerk(PerkLib.MaraesGiftFertility, 0, 0, 0, 0);
			outputText("\n\n<b>(Gained Perk: Maraes Gift Fertility!)</b>");
		}
		if (!player.hasPerk(PerkLib.MaraesGiftProfractory)) {
			player.createPerk(PerkLib.MaraesGiftProfractory, 0, 0, 0, 0);
			outputText("\n\n<b>(Gained Perk: Maraes Gift Profractory!)</b>");
		}
		if (!player.hasPerk(PerkLib.MaraesGiftStud)) {
			player.createPerk(PerkLib.MaraesGiftStud, 0, 0, 0, 0);
			outputText("\n\n<b>(Gained Perk: Maraes Gift Stud!)</b>");
		}
		if (!player.hasPerk(PerkLib.NinetailsKitsuneOfBalance)) {
			player.createPerk(PerkLib.NinetailsKitsuneOfBalance, 0, 0, 0, 0);
			outputText("\n\n<b>(Gained Perk: 9T Kitsune Of Balance!)</b>");
		}
		if (!player.hasPerk(PerkLib.MilkMaid)) {
			player.createPerk(PerkLib.MilkMaid, 1, 0, 0, 0);
			outputText("\n\n<b>(Gained Perk: MilkMaid!)</b>");
		}
		if (!player.hasPerk(PerkLib.OneTrackMind)) {
			player.createPerk(PerkLib.OneTrackMind, 0, 0, 0, 0);
			outputText("\n\n<b>(Gained Perk: One Track Mind!)</b>");
		}
		if (!player.hasPerk(PerkLib.PureAndLoving)) {
			player.createPerk(PerkLib.PureAndLoving, 0, 0, 0, 0);
			outputText("\n\n<b>(Gained Perk: Pure And Loving!)</b>");
		}
		if (!player.hasPerk(PerkLib.PurityBlessing)) {
			player.createPerk(PerkLib.PurityBlessing, 0, 0, 0, 0);
			outputText("\n\n<b>(Gained Perk: Purity Blessing!)</b>");
		}
		if (!player.hasPerk(PerkLib.SensualLover)) {
			player.createPerk(PerkLib.SensualLover, 0, 0, 0, 0);
			outputText("\n\n<b>(Gained Perk: Sensual Lover!)</b>");
		}
		if (!player.hasPerk(PerkLib.ThickSkin)) {
			player.createPerk(PerkLib.ThickSkin, 0, 0, 0, 0);
			outputText("\n\n<b>(Gained Perk: Thick Skin!)</b>");
		}
		if (player.hasPerk(PerkLib.Perfection) && !player.hasPerk(PerkLib.Creationism)) {
			player.createPerk(PerkLib.Creationism, 0, 0, 0, 0);
			outputText("\n\n<b>(Gained Perk: Creationism!)</b>");
		}
		if (player.hasPerk(PerkLib.SoulPowered) && !player.hasPerk(PerkLib.AllSeeing)) {
			player.createPerk(PerkLib.AllSeeing, 0, 0, 0, 0);
			outputText("\n\n<b>(Gained Perk: All-Seeing!)</b>");
		}
		if (player.hasPerk(PerkLib.SoulOfSteel) && !player.hasPerk(PerkLib.GodOfSteel)) {
			player.createPerk(PerkLib.GodOfSteel, 0, 0, 0, 0);
			outputText("\n\n<b>(Gained Perk: God of Steel!)</b>");
		}
		if (player.hasPerk(PerkLib.BlessedByLadyGodiva) && !player.hasPerk(PerkLib.LadyGodivasFavoriteChild)) {
			player.createPerk(PerkLib.LadyGodivasFavoriteChild, 0, 0, 0, 0);
			outputText("\n\n<b>(Gained Perk: Lady Godiva's favorite Child!)</b>");
		}
		if (player.hasPerk(PerkLib.Surgeon) && !player.hasPerk(PerkLib.Medic)) {
			player.createPerk(PerkLib.Medic, 0, 0, 0, 0);
			outputText("\n\n<b>(Gained Perk: MEDIC!!!!)</b>");
		}
		if (player.hasPerk(PerkLib.Cardinal) && !player.hasPerk(PerkLib.Pope)) {
			player.createPerk(PerkLib.Pope, 0, 0, 0, 0);
			outputText("\n\n<b>(Gained Perk: Pope!)</b>");
		}
		if (player.hasPerk(PerkLib.President) && !player.hasPerk(PerkLib.Nerd)) {
			player.createPerk(PerkLib.Nerd, 0, 0, 0, 0);
			outputText("\n\n<b>(Gained Perk: NERD!!!!)</b>");
		}
		if (player.hasPerk(PerkLib.SpysEnemy) && !player.hasPerk(PerkLib.ShitYouTouchedSasha)) {
			player.createPerk(PerkLib.ShitYouTouchedSasha, 0, 0, 0, 0);
			outputText("\n\n<b>(Gained Perk: SHIT YOU TOUCHED SASHA!!!)</b>");
		}
		if (player.hasPerk(PerkLib.ZZZ) && !player.hasPerk(PerkLib.Lazy)) {
			player.createPerk(PerkLib.Lazy, 0, 0, 0, 0);
			outputText("\n\n<b>(Gained Perk: LAZY!!!!)</b>");
		}/*if (player.hasPerk(PerkLib.) && !player.hasPerk(PerkLib.)) {
			player.createPerk(PerkLib., 0, 0, 0, 0);
			outputText("\n\n<b>(Gained Perk: !)</b>");
		}*/
		if (player.hasPerk(PerkLib.PartyBoyGirl) && !player.hasPerk(PerkLib.MattressActressActor)) {
			player.createPerk(PerkLib.MattressActressActor, 0, 0, 0, 0);
			outputText("\n\n<b>(Gained Perk: Mattress Actress/Actor!)</b>");
		}
		if (player.hasPerk(PerkLib.Weap0n) && !player.hasPerk(PerkLib.Arm0r)) {
			player.createPerk(PerkLib.Arm0r, 0, 0, 0, 0);
			outputText("\n\n<b>(Gained Perk: Armor!)</b>");
		}
		if (player.hasPerk(PerkLib.Fellowship) && !player.hasPerk(PerkLib.Alliance)) {
			player.createPerk(PerkLib.Alliance, 0, 0, 0, 0);
			outputText("\n\n<b>(Gained Perk: Alliance!)</b>");
		}
		if (player.hasPerk(PerkLib.SexChampion) && !player.hasPerk(PerkLib.SexDeity)) {
			player.createPerk(PerkLib.SexDeity, 0, 0, 0, 0);
			outputText("\n\n<b>(Gained Perk: Sex Deity!)</b>");
		}
		if (flags[kFLAGS.PUMPKIN_FUCK_YEAR_DONE] == 0) flags[kFLAGS.PUMPKIN_FUCK_YEAR_DONE] = date.fullYear;
		doNext(SoulforceCheats);
	}
	public function PerkGalore2():void {
		if (!player.hasPerk(PerkLib.PiercedCrimstone)) {
			player.createPerk(PerkLib.PiercedCrimstone, 5, 0, 0, 0);
			outputText("\n\n<b>(Gained Perk: Pierced: Crimstone!)</b>");
		}
		if (!player.hasPerk(PerkLib.PiercedFertite)) {
			player.createPerk(PerkLib.PiercedFertite, 5, 0, 0, 0);
			outputText("\n\n<b>(Gained Perk: Pierced: Fertite!)</b>");
		}
		if (!player.hasPerk(PerkLib.PiercedFurrite)) {
			player.createPerk(PerkLib.PiercedFurrite, 0, 0, 0, 0);
			outputText("\n\n<b>(Gained Perk: Pierced: Furrite!)</b>");
		}
		if (!player.hasPerk(PerkLib.PiercedLethite)) {
			player.createPerk(PerkLib.PiercedLethite, 0, 0, 0, 0);
			outputText("\n\n<b>(Gained Perk: Pierced: Lethite!)</b>");
		}
		if (!player.hasPerk(PerkLib.BroodMother)) {
			player.createPerk(PerkLib.BroodMother, 0, 0, 0, 0);
			outputText("\n\n<b>(Gained Perk: Brood Mother!)</b>");
		}
		if (!player.hasPerk(PerkLib.Androgyny)) {
			player.createPerk(PerkLib.Androgyny, 0, 0, 0, 0);
			outputText("\n\n<b>(Gained Perk: Androgyny!)</b>");
		}
		if (!player.hasPerk(PerkLib.BasiliskWomb)) {
			player.createPerk(PerkLib.BasiliskWomb, 0, 0, 0, 0);
			outputText("\n\n<b>(Gained Perk: Basilisk Womb!)</b>");
		}
		if (!player.hasPerk(PerkLib.BunnyEggs)) {
			player.createPerk(PerkLib.BunnyEggs, 0, 0, 0, 0);
			outputText("\n\n<b>(Gained Perk: Bunny Eggs!)</b>");
		}
		if (!player.hasPerk(PerkLib.DeityJobMunchkin)) {
			player.createPerk(PerkLib.DeityJobMunchkin, 0, 0, 0, 0);
			outputText("\n\n<b>(Gained Perk: Deity Job: Munchkin!)</b>");
		}
		if (!player.hasPerk(PerkLib.Diapause)) {
			player.createPerk(PerkLib.Diapause, 0, 0, 0, 0);
			outputText("\n\n<b>(Gained Perk: Diapause!)</b>");
		}
		if (!player.hasPerk(PerkLib.Feeder)) {
			player.createPerk(PerkLib.Feeder, 0, 0, 0, 0);
			outputText("\n\n<b>(Gained Perk: Feeder!)</b>");
		}
		if (!player.hasPerk(PerkLib.HarpyWomb)) {
			player.createPerk(PerkLib.HarpyWomb, 0, 0, 0, 0);
			outputText("\n\n<b>(Gained Perk: Harpy Womb!)</b>");
		}
		if (!player.hasPerk(PerkLib.ImprovedVenomGland)) {
			player.createPerk(PerkLib.ImprovedVenomGland, 0, 0, 0, 0);
			outputText("\n\n<b>(Gained Perk: Improved Venom Gland!)</b>");
		}
		if (!player.hasPerk(PerkLib.MinotaurCumResistance)) {
			player.createPerk(PerkLib.MinotaurCumResistance, 0, 0, 0, 0);
			outputText("\n\n<b>(Gained Perk: Minotaur Cum Resistance!)</b>");
		}
		if (!player.hasPerk(PerkLib.BasiliskResistance)) {
			player.createPerk(PerkLib.BasiliskResistance, 0, 0, 0, 0);
			outputText("\n\n<b>(Gained Perk: Basilisk Resistance!)</b>");
		}
		if (!player.hasPerk(PerkLib.Cornucopia)) {
			player.createPerk(PerkLib.Cornucopia, 0, 0, 0, 0);
			outputText("\n\n<b>(Gained Perk: Cornucopia!)</b>");
		}
		if (!player.hasPerk(PerkLib.DemonicLethicite)) {
			player.createPerk(PerkLib.DemonicLethicite, 0, 0, 0, 0);
			outputText("\n\n<b>(Gained Perk: Demonic Lethicite!)</b>");
		}
		if (!player.hasPerk(PerkLib.DemonSlayer)) {
			player.createPerk(PerkLib.DemonSlayer, 0.1, 0, 0, 0);
			outputText("\n\n<b>(Gained Perk: Demon Slayer!)</b>");
		}
		if (!player.hasPerk(PerkLib.ElvenBounty)) {
			player.createPerk(PerkLib.ElvenBounty, 0, 15, 0, 0);
			outputText("\n\n<b>(Gained Perk: Elven Bounty!)</b>");
		}
		if (!player.hasPerk(PerkLib.FeralHunter)) {
			player.createPerk(PerkLib.FeralHunter, 0.1, 0, 0, 0);
			outputText("\n\n<b>(Gained Perk: Feral Hunter!)</b>");
		}
		if (!player.hasPerk(PerkLib.MarbleResistant)) {
			player.createPerk(PerkLib.MarbleResistant, 0, 0, 0, 0);
			outputText("\n\n<b>(Gained Perk: Marble Resistant!)</b>");
		}
		if (!player.hasPerk(PerkLib.Misdirection)) {
			player.createPerk(PerkLib.Misdirection, 0, 0, 0, 0);
			outputText("\n\n<b>(Gained Perk: Misdirection!)</b>");
		}
		if (!player.hasPerk(PerkLib.OmnibusGift)) {
			player.createPerk(PerkLib.OmnibusGift, 0, 0, 0, 0);
			outputText("\n\n<b>(Gained Perk: Omnibus Gift!)</b>");
		}
		if (!player.hasPerk(PerkLib.PilgrimsBounty)) {
			player.createPerk(PerkLib.PilgrimsBounty, 0, 0, 0, 0);
			outputText("\n\n<b>(Gained Perk: Pilgrims Bounty!)</b>");
		}
		if (!player.hasPerk(PerkLib.ProductivityDrugs)) {
			player.createPerk(PerkLib.ProductivityDrugs,player.cor,10,player.lib,0);
			outputText("\n\n<b>(Gained Perk: Productivity Drugs!)</b>");
		}
		if (!player.hasPerk(PerkLib.SenseCorruption)) {
			player.createPerk(PerkLib.SenseCorruption, 0, 0, 0, 0);
			outputText("\n\n<b>(Gained Perk: Sense Corruption!)</b>");
		}
		if (!player.hasPerk(PerkLib.SenseWrath)) {
			player.createPerk(PerkLib.SenseWrath, 0, 0, 0, 0);
			outputText("\n\n<b>(Gained Perk: Sense Wrath!)</b>");
		}
		if (!player.hasPerk(PerkLib.Whispered)) {
			player.createPerk(PerkLib.Whispered, 0, 0, 0, 0);
			outputText("\n\n<b>(Gained Perk: Whispered!)</b>");
		}
		if (!player.hasPerk(PerkLib.ControlledBreath)) {
			player.createPerk(PerkLib.ControlledBreath, 0, 0, 0, 0);
			outputText("\n\n<b>(Gained Perk: Controlled Breath!)</b>");
		}
		if (!player.hasPerk(PerkLib.CleansingPalm)) {
			player.createPerk(PerkLib.CleansingPalm, 0, 0, 0, 0);
			outputText("\n\n<b>(Gained Perk: Cleansing Palm!)</b>");
		}
		if (!player.hasPerk(PerkLib.Enlightened)) {
			player.createPerk(PerkLib.Enlightened, 0, 0, 0, 0);
			outputText("\n\n<b>(Gained Perk: Enlightened!)</b>");
		}
		if (!player.hasPerk(PerkLib.HistoryAlchemist) && !player.hasPerk(PerkLib.PastLifeAlchemist)) {
			player.createPerk(PerkLib.HistoryAlchemist, 0, 0, 0, 0);
			outputText("\n\n<b>(Gained Perk: History: Alchemist!)</b>");
		}
		if (!player.hasPerk(PerkLib.HistoryCultivator) && !player.hasPerk(PerkLib.PastLifeCultivator)) {
			player.createPerk(PerkLib.HistoryCultivator, 0, 0, 0, 0);
			outputText("\n\n<b>(Gained Perk: History: Cultivator!)</b>");
		}
		if (!player.hasPerk(PerkLib.HistoryFighter) && !player.hasPerk(PerkLib.PastLifeFighter)) {
			player.createPerk(PerkLib.HistoryFighter, 0, 0, 0, 0);
			outputText("\n\n<b>(Gained Perk: History: Fighter!)</b>");
		}
		if (!player.hasPerk(PerkLib.HistoryFortune) && !player.hasPerk(PerkLib.PastLifeFortune)) {
			player.createPerk(PerkLib.HistoryFortune, 0, 0, 0, 0);
			outputText("\n\n<b>(Gained Perk: History: Fortune!)</b>");
		}
		if (!player.hasPerk(PerkLib.HistoryHealer) && !player.hasPerk(PerkLib.PastLifeHealer)) {
			player.createPerk(PerkLib.HistoryHealer, 0, 0, 0, 0);
			outputText("\n\n<b>(Gained Perk: History: Healer!)</b>");
		}
		if (!player.hasPerk(PerkLib.HistoryReligious) && !player.hasPerk(PerkLib.PastLifeReligious)) {
			player.createPerk(PerkLib.HistoryReligious, 0, 0, 0, 0);
			outputText("\n\n<b>(Gained Perk: History: Religious!)</b>");
		}
		if (!player.hasPerk(PerkLib.HistoryScholar) && !player.hasPerk(PerkLib.PastLifeScholar)) {
			player.createPerk(PerkLib.HistoryScholar, 0, 0, 0, 0);
			outputText("\n\n<b>(Gained Perk: History: Scholar!)</b>");
		}
		if (!player.hasPerk(PerkLib.HistoryScout) && !player.hasPerk(PerkLib.PastLifeScout)) {
			player.createPerk(PerkLib.HistoryScout, 0, 0, 0, 0);
			outputText("\n\n<b>(Gained Perk: History: Scout!)</b>");
		}
		if (!player.hasPerk(PerkLib.HistorySlacker) && !player.hasPerk(PerkLib.PastLifeSlacker)) {
			player.createPerk(PerkLib.HistorySlacker, 0, 0, 0, 0);
			outputText("\n\n<b>(Gained Perk: History: Slacker!)</b>");
		}
		if (!player.hasPerk(PerkLib.HistorySlut) && !player.hasPerk(PerkLib.PastLifeSlut)) {
			player.createPerk(PerkLib.HistorySlut, 0, 0, 0, 0);
			outputText("\n\n<b>(Gained Perk: History: Slut!)</b>");
		}
		if (!player.hasPerk(PerkLib.HistorySmith) && !player.hasPerk(PerkLib.PastLifeSmith)) {
			player.createPerk(PerkLib.HistorySmith, 0, 0, 0, 0);
			outputText("\n\n<b>(Gained Perk: History: Smith!)</b>");
		}
		if (!player.hasPerk(PerkLib.HistoryTactician) && !player.hasPerk(PerkLib.PastLifeTactician)) {
			player.createPerk(PerkLib.HistoryTactician, 0, 0, 0, 0);
			outputText("\n\n<b>(Gained Perk: History: Tactician!)</b>");
		}
		if (!player.hasPerk(PerkLib.HistoryWhore) && !player.hasPerk(PerkLib.PastLifeWhore)) {
			player.createPerk(PerkLib.HistoryWhore, 0, 0, 0, 0);
			outputText("\n\n<b>(Gained Perk: History: Whore!)</b>");
		}
		if (!player.hasPerk(PerkLib.HistoryFeral) && !player.hasPerk(PerkLib.PastLifeFeral)) {
			player.createPerk(PerkLib.HistoryFeral, 0, 0, 0, 0);
			outputText("\n\n<b>(Gained Perk: History: Feral!)</b>");
		}
		doNext(SoulforceCheats);
	}
	public function unPerkGalore2Part():void {
		if (player.hasPerk(PerkLib.PrestigeJobSeer)) {
			player.removePerk(PerkLib.PrestigeJobSeer);
			outputText("\n\n<b>(Lost Perk: Prestige Job: Seer!)</b>");
		}
		if (player.hasPerk(PerkLib.PrestigeJobSoulArcher)) {
			player.removePerk(PerkLib.PrestigeJobSoulArcher);
			outputText("\n\n<b>(Lost Perk: Prestige Job: Soul Archer!)</b>");
		}
		doNext(SoulforceCheats);
	}
	public function StatsAscensionMenu():void {
		menu();
		addButton(0, "Ascension", StatsAscensionMenu2);
		addButton(5, "Str", StatsMenuCore, "Str").hint("Adj Str.");
		addButton(6, "Tou", StatsMenuCore, "Tou").hint("Adj Tou.");
		addButton(7, "Spe", StatsMenuCore, "Spe").hint("Adj Spe.");
		addButton(8, "Int", StatsMenuCore, "Int").hint("Adj Int.");
		addButton(9,"Wis", StatsMenuCore, "Wis").hint("Adj Wis.");
		addButton(10, "Tone/Thicc/Fem", StatsMenuToneThicknessFeminity).hint("Adj Tone/Thickness/Feminity.");
		addButton(11,"Lib", StatsMenuCore, "Lib").hint("Adj Lib.");
		addButton(12,"Sen", StatsMenuCore, "Sen").hint("Adj Sens.");
		addButton(13,"Cor", StatsMenuCore, "Cor").hint("Adj Cor.");
		addButton(14, "Back", SoulforceCheats);
	}
	public function StatsAscensionMenu2():void {
		menu();
		addButton(0, "EarlyAscension", EarlyAscension).hint("Allowing premature ascension.");
		addButton(1, "NG tier ++", IncreaseAscensionCounter).hint("Allowing you to increase ascension counter.");
		if (flags[kFLAGS.NEW_GAME_PLUS_LEVEL] > 0) addButton(2, "NG tier --", DecreaseAscensionCounter).hint("Allowing you to decrease ascension counter.");
		addButton(5, "AscenPerks01", AddAscenionPerkPoints, 1).hint("Add 1 ascension perk point for use during ascending to the next NG+ tier.");
		addButton(6, "AscenPerks05", AddAscenionPerkPoints, 5).hint("Add 5 ascension perk points for use during ascending to the next NG+ tier.");
		addButton(7, "AscenPerks10", AddAscenionPerkPoints, 10).hint("Add 10 ascension perk points for use during ascending to the next NG+ tier.");
		addButton(8, "AscenPerks50", AddAscenionPerkPoints, 50).hint("Add 50 ascension perk points for use during ascending to the next NG+ tier.");
		addButton(9, "AscenPerks100", AddAscenionPerkPoints, 100).hint("Add 100 ascension perk points for use during ascending to the next NG+ tier.");
		addButton(14, "Back", StatsAscensionMenu);
	}
	public function modFlagsMenu():void
	{
		menu();
		clearOutput();
		outputText("A menu where you can edit some flags that are useful for debugging.");
		outputText("\n\nTotal Times Transformed: " + flags[kFLAGS.TIMES_TRANSFORMED] + "");
		addButton(0, "T Add 1", modStatFlags, "timesTransformed", 1).hint("Add 1 to times transformed");
		addButton(1, "T Add 10", modStatFlags, "timesTransformed", 10).hint("Add 10 to times transformed");
		addButton(5, "T Sub 1", modStatFlags, "timesTransformed", -1).hint("Subtract 1 from times transformed");
		addButton(6, "T Sub 10", modStatFlags, "timesTransformed", -10).hint("Subtract 10 from times transformed");
		addButton(14, "Back", SoulforceCheats);
	}
	public function StatsMenuCore(type:String = "Str"):void{
		menu();
		addButton(0, "Inc +1", ModCoreStats,type,1).hint("Add 1 to " + type +".");
		addButton(5, "Dec -1", ModCoreStats,type,-1).hint("Substract 1 from " + type +".");
		addButton(1, "Inc +10", ModCoreStats,type,10).hint("Add 10 to " + type +".");
		addButton(6, "Dec -10", ModCoreStats,type,-10).hint("Substract 10 from " + type +".");
		if (type != "Tone" || type != "Thicc" || type != "Fem") {
			addButton(2, "Inc +50", ModCoreStats,type,50).hint("Add 50 to " + type +".");
			addButton(7, "Dec -50", ModCoreStats,type,-50).hint("Substract 50 from " + type +".");
			addButton(3, "Inc +200", ModCoreStats,type,200).hint("Add 200 to " + type +".");
			addButton(8, "Dec -200", ModCoreStats,type,-200).hint("Substract 200 from " + type +".");
			addButton(4, "Inc +1000", ModCoreStats,type,1000).hint("Add 1000 to " + type +".");
			addButton(9, "Dec -1000", ModCoreStats,type,-1000).hint("Substract 1000 from " + type +".");
		}
		addButton(14, "Back", StatsAscensionMenu);
	}

	public function StatsMenuToneThicknessFeminity():void {
		menu();
		addButton(0, "Tone +1", ModCoreStats, "Tone", 1).hint("Add 1 to Tone.");
		addButton(1, "Tone +10", ModCoreStats, "Tone", 10).hint("Add 10 to Tone.");
		addButton(2, "Tone -1", ModCoreStats, "Tone", -1).hint("Substract 1 from Tone.");
		addButton(3, "Tone -10", ModCoreStats, "Tone", -10).hint("Substract 10 from Tone.");
		addButton(5, "Thicc +1", ModCoreStats, "Thickness", 1).hint("Add 1 to Thicc.");
		addButton(6, "Thicc +10", ModCoreStats, "Thickness", 10).hint("Add 10 to Thicc.");
		addButton(7, "Thicc -1", ModCoreStats, "Thickness", -1).hint("Substract 1 from Thicc.");
		addButton(8, "Thicc -10", ModCoreStats, "Thickness", -10).hint("Substract 10 from Thicc.");
		addButton(10, "Fem +1", ModCoreStats, "Feminity", 1).hint("Add 1 to Feminity.");
		addButton(11, "Fem +10", ModCoreStats, "Feminity", 10).hint("Add 10 to Feminity.");
		addButton(12, "Fem -1", ModCoreStats, "Feminity", -1).hint("Substract 1 from Feminity.");
		addButton(13, "Fem -10", ModCoreStats, "Feminity", -10).hint("Substract 10 from Feminity.");
		addButton(14, "Back", StatsAscensionMenu);
	}

	public function PerksGemsEXP():void {
		statScreenRefresh();
		menu();
		addButton(0, "Add 1 PerkP", perkPointsCheat, 1).hint("Add 1 perk point.");
		addButton(1, "Add 5 PerkP", perkPointsCheat, 5).hint("Add 5 perk points.");
		addButton(2, "Add 10 PerkP", perkPointsCheat, 10).hint("Add 10 perk points.");
		addButton(3, "Sub 10 PerkP", perkPointsCheat, -10).hint("Substract 10 perk points.");
		if (player.hasPerk(PerkLib.SoulAncestor)) addButton(4, "10-12 St.", Stage10to12SoulPerks).hint("Remove all soul cultivator related perks for stages 10-12 of cultivation to keep save compatibility with public build saves.");
		addButton(5, "Add Gems 1", addGemsXP, "Gems", 100).hint("Add 100 gems.");
		addButton(6, "Add Gems 2", addGemsXP, "Gems", 1000).hint("Add 1,000 gems.");
		addButton(7, "Add Gems 3", addGemsXP, "Gems", 10000).hint("Add 10,000 gems.");
		addButton(8, "Sub Gems 1", addGemsXP, "Gems", -10000).hint("Substract 10,000 gems.");
		if (!player.hasPerk(PerkLib.HclassHeavenTribulationSurvivor)) addButton(9, "Trib Perk", TribulationPerks).hint("Add E class Tribulation survivor perk.");
		addButton(10, "Add EXP 1", addGemsXP, "XP", 100).hint("Add 100 EXP.");
		addButton(11, "Add EXP 2", addGemsXP, "XP", 1000).hint("Add 1,000 EXP.");
		addButton(12, "Add EXP 3", addGemsXP, "XP", 10000).hint("Add 10,000 EXP.");
		addButton(13, "Add EXP 4", addGemsXP, "XP", 100000).hint("Add 100,000 EXP.");
		addButton(14, "Back", SoulforceCheats);
	}
	public function LevelDeLevel():void {
		statScreenRefresh();
		menu();
		if (player.level < CoC.instance.levelCap) addButton(0, "Add 1 LvL", addsubLvl, "Lvl", 1).hint("Add 1 Level (with stat and perk points).");
		if (player.level < CoC.instance.levelCap - 9) addButton(1, "Add 10 LvL's", addsubLvl, "Lvl", 10).hint("Add 10 Levels (with stat and perk points).");
		if (player.level < CoC.instance.levelCap - 19) addButton(2, "Add 20 LvL's", addsubLvl, "Lvl", 20).hint("Add 20 Levels (with stat and perk points).");
		if (player.level < CoC.instance.levelCap - 49) addButton(3, "Add 50 LvL's", addsubLvl, "Lvl", 50).hint("Add 50 Levels (with stat and perk points).");
		if (player.level < CoC.instance.levelCap - 99) addButton(4, "Add 100 LvL's", addsubLvl, "Lvl", 100).hint("Add 100 Levels (with stat and perk points).");
		if (player.level > 0) addButton(5, "Sub 1 LvL", addsubLvl, "DLvl", 1).hint("Substract 1 Level (keeping stat and perk points).");
		if (player.level > 9) addButton(6, "Sub 10 LvL's", addsubLvl, "DLvl", 10).hint("Substract 10 Levels (keeping stat and perk points).");
		if (player.level > 19) addButton(7, "Sub 20 LvL's", addsubLvl, "DLvl", 20).hint("Substract 20 Levels (keeping stat and perk points).");
		if (player.level > 49) addButton(8, "Sub 50 LvL's", addsubLvl, "DLvl", 50).hint("Substract 50 Levels (keeping stat and perk points).");
		if (player.level > 99) addButton(9, "Sub 100 LvL's", addsubLvl, "DLvl", 100).hint("Substract 100 Levels (keeping stat and perk points).");
		if (player.negativeLevel > 0) addButton(10, "-1 Neg LvL (" + player.negativeLevel + ")", function _():void{ player.negativeLevel -= 1; LevelDeLevel(); }).hint("Recover 1 negative level.");
		addButton(14, "Back", SoulforceCheats);
	}
	public function BodyStateMenu():void {
		menu();
		addButton(0, "Height U1", AddTallness1).hint("Add 2 to Height.");
		addButton(2, "Height D1", SubTallness1).hint("Substract 2 from Height.");
		addButton(1, "Height U2", AddTallness2).hint("Add 12 to Height.");
		addButton(3, "Height D2", SubTallness2).hint("Substract 12 from Height.");
		addButton(4, "Hair L. Up", AddHairLength).hint("Add 2 to Hair Length.");
		addButton(9, "Hair L. Down", SubHairLength).hint("Substract 2 from Hair Length.");
		addButton(5, "Cup Up", AddCupSize).hint("Add 1 to Cup Size.");
		addButton(6, "Cup Down", SubCupSize).hint("Substract 1 from Cup Size.");
		addButton(7, "Cock Up", AddCockLength).hint("Add 1 to Cock Length.");
		addButton(8, "Cock Down", SubCockLength).hint("Substract 1 from Cock Length.");
		addButton(10, "Add Pussy", AddPussy).hint("Add Vagina.");
		addButton(11, "Rem Pussy", RemovePussy).hint("Remove Vagina.");
		addButton(12, "Add C+B", AddCockBalls).hint("Add Cock+Balls.");
		addButton(13, "Rem C+B", RemoveCockBalls).hint("Remove Cock+Balls.");
		addButton(14, "Back", SoulforceCheats);
	}
	public function AddTallness1():void {
		player.tallness += 2;
		if (player.tallness >= 132) player.tallness = 132;
		BodyStateMenu();
	}
	public function AddTallness2():void {
		player.tallness += 12;
		if (player.tallness >= 132) player.tallness = 132;
		BodyStateMenu();
	}
	public function AddHairLength():void {
		player.hairLength += 2;
		BodyStateMenu();
	}
	public function AddCupSize():void {
		var growth:int = 1;
		if (player.breastRows[0].breastRating < 2) growth++;
		player.growTits(growth, player.breastRows.length, true, 3);
		BodyStateMenu();
	}
	public function AddCockLength():void {
		outputText("\n\n");
		player.cocks[0].cockLength += 1;
		player.lengthChange(1, 1);
		BodyStateMenu();
	}
	public function AddPussy():void {
		player.createVagina();
		player.clitLength = .25;
		if (player.fertility <= 5) player.fertility = 6;
		BodyStateMenu();
	}
	public function AddCockBalls():void {
		player.createCock(4);
		if (player.balls <= 1) {
			player.balls = 2;
			player.ballSize = 1;
		}
		BodyStateMenu();
	}
	public function SubTallness1():void {
		player.tallness -= 2;
		if (player.tallness < 42) player.tallness = 42;
		BodyStateMenu();
	}
	public function SubTallness2():void {
		player.tallness -= 12;
		if (player.tallness < 42) player.tallness = 42;
		BodyStateMenu();
	}
	public function SubHairLength():void {
		player.hairLength -= 2;
		if (player.hairLength < 0) player.hairLength = 0;
		BodyStateMenu();
	}
	public function SubCupSize():void {
		if (player.breastRows[0].breastRating >= 1) player.breastRows[0].breastRating--;
		BodyStateMenu();
	}
	public function SubCockLength():void {
		var index:int = 0;
		outputText("\n\n");
		player.cocks[0].cockLength -= 1;
		player.lengthChange(-1, 1);
		if (player.cocks[index].cockLength < 2) {
			outputText("  ");
			player.killCocks(1);
		}
		BodyStateMenu();
	}
	public function RemovePussy():void {
		player.clitLength = .25;
		player.removeVagina(0, 1);
		BodyStateMenu();
	}
	public function RemoveCockBalls():void {
		player.killCocks(1);
		if (player.balls > 1) {
			player.balls = 0;
			player.ballSize = 0;
		}
		BodyStateMenu();
	}

	/*if (player.breastRows.length == 0) {
					outputText("A perfect pair of B cup breasts, complete with tiny nipples, form on your chest.");
					player.createBreastRow();
					player.breastRows[0].breasts = 2;
					//player.breastRows[0].breastsPerRow = 2;
					player.breastRows[0].nipplesPerBreast = 1;
					player.breastRows[0].breastRating = 2;
					outputText("\n");
				}
			}*/
	public function FasterOrInstantCampNPCRecruitment():void {
		menu();
		addButton(0, "E.I.K.", EmberIsabellaKiha).hint("Ember / Isabella / Kiha (If PC have all 3 nothing will happen after choosing this option.)");
		if (flags[kFLAGS.ETNA_FOLLOWER] < 2) addButton(1, "Etna", SuccubusishMantioreOnLeash);
		if (flags[kFLAGS.KINDRA_FOLLOWER] < 1) addButton(2, "Kindra", KindraMemory5);
		if (flags[kFLAGS.KINDRA_DEFEATS_COUNTER] >= 1 && flags[kFLAGS.KINDRA_LVL_UP] == 6) addButton(3, "Kindra 1UP", Kindra1stLvLUp);
		if (flags[kFLAGS.KINDRA_DEFEATS_COUNTER] >= 1 && flags[kFLAGS.KINDRA_LVL_UP] == 7) addButton(3, "Kindra 2UP", Kindra2ndLvLUp);
		if (flags[kFLAGS.KINDRA_DEFEATS_COUNTER] >= 1 && flags[kFLAGS.KINDRA_LVL_UP] == 8) addButton(3, "Kindra 3UP", Kindra3rdLvLUp);
		if (flags[kFLAGS.KINDRA_LVL_UP] >= 7) addButton(4, "Kindra DeLvL", KindraTestDeLvL);
		if (flags[kFLAGS.EMBER_DEFEATS_COUNTER] >= 1 && flags[kFLAGS.EMBER_LVL_UP] < 1) addButton(5, "Ember 1UP", Ember1stLvLUp);
		if (flags[kFLAGS.EMBER_DEFEATS_COUNTER] >= 1 && flags[kFLAGS.EMBER_LVL_UP] == 1) addButton(5, "Ember 2UP", Ember2ndLvLUp);
		if (flags[kFLAGS.EMBER_DEFEATS_COUNTER] >= 1 && flags[kFLAGS.EMBER_LVL_UP] == 2) addButton(5, "Ember 3UP", Ember3rdLvLUp);
		if (flags[kFLAGS.EMBER_DEFEATS_COUNTER] >= 1 && flags[kFLAGS.EMBER_LVL_UP] == 3) addButton(5, "Ember 4UP", Ember4thLvLUp);
		if (flags[kFLAGS.EMBER_DEFEATS_COUNTER] >= 1 && flags[kFLAGS.EMBER_LVL_UP] == 4) addButton(5, "Ember 5UP", Ember5thLvLUp);
		if (flags[kFLAGS.EMBER_DEFEATS_COUNTER] >= 1 && flags[kFLAGS.EMBER_LVL_UP] == 5) addButton(5, "Ember 6UP", Ember6thLvLUp);
		if (flags[kFLAGS.EMBER_DEFEATS_COUNTER] >= 1 && flags[kFLAGS.EMBER_LVL_UP] == 6) addButton(5, "Ember 7UP", Ember7thLvLUp);
		if (flags[kFLAGS.ISABELLA_DEFEATS_COUNTER] >= 1 && flags[kFLAGS.ISABELLA_LVL_UP] < 1) addButton(6, "Isabella 1UP", Isabella1stLvLUp);
		if (flags[kFLAGS.ISABELLA_DEFEATS_COUNTER] >= 1 && flags[kFLAGS.ISABELLA_LVL_UP] == 1) addButton(6, "Isabella 2UP", Isabella2ndLvLUp);
		if (flags[kFLAGS.ISABELLA_DEFEATS_COUNTER] >= 1 && flags[kFLAGS.ISABELLA_LVL_UP] == 2) addButton(6, "Isabella 3UP", Isabella3rdLvLUp);
		if (flags[kFLAGS.ISABELLA_DEFEATS_COUNTER] >= 1 && flags[kFLAGS.ISABELLA_LVL_UP] == 3) addButton(6, "Isabella 4UP", Isabella4thLvLUp);
		if (flags[kFLAGS.ISABELLA_DEFEATS_COUNTER] >= 1 && flags[kFLAGS.ISABELLA_LVL_UP] == 4) addButton(6, "Isabella 5UP", Isabella5thLvLUp);
		if (flags[kFLAGS.ISABELLA_DEFEATS_COUNTER] >= 1 && flags[kFLAGS.ISABELLA_LVL_UP] == 5) addButton(6, "Isabella 6UP", Isabella6thLvLUp);
		if (flags[kFLAGS.ISABELLA_DEFEATS_COUNTER] >= 1 && flags[kFLAGS.ISABELLA_LVL_UP] == 6) addButton(6, "Isabella 7UP", Isabella7thLvLUp);
		if (flags[kFLAGS.KIHA_DEFEATS_COUNTER] >= 1 && flags[kFLAGS.KIHA_LVL_UP] < 1) addButton(7, "Kiha 1UP", Kiha1stLvLUp);
		if (flags[kFLAGS.KIHA_DEFEATS_COUNTER] >= 1 && flags[kFLAGS.KIHA_LVL_UP] == 1) addButton(7, "Kiha 2UP", Kiha2ndLvLUp);
		if (flags[kFLAGS.KIHA_DEFEATS_COUNTER] >= 1 && flags[kFLAGS.KIHA_LVL_UP] == 2) addButton(7, "Kiha 3UP", Kiha3rdLvLUp);
		if (flags[kFLAGS.KIHA_DEFEATS_COUNTER] >= 1 && flags[kFLAGS.KIHA_LVL_UP] == 3) addButton(7, "Kiha 4UP", Kiha4thLvLUp);
		if (flags[kFLAGS.KIHA_DEFEATS_COUNTER] >= 1 && flags[kFLAGS.KIHA_LVL_UP] == 4) addButton(7, "Kiha 5UP", Kiha5thLvLUp);
		if (flags[kFLAGS.KIHA_DEFEATS_COUNTER] >= 1 && flags[kFLAGS.KIHA_LVL_UP] == 5) addButton(7, "Kiha 6UP", Kiha6thLvLUp);
		if (flags[kFLAGS.KIHA_DEFEATS_COUNTER] >= 1 && flags[kFLAGS.KIHA_LVL_UP] == 6) addButton(7, "Kiha 7UP", Kiha7thLvLUp);
		if (flags[kFLAGS.ETNA_DEFEATS_COUNTER] >= 1 && flags[kFLAGS.ETNA_LVL_UP] < 1) addButton(8, "Etna 1UP", Etna1stLvLUp);
		if (flags[kFLAGS.ETNA_DEFEATS_COUNTER] >= 1 && flags[kFLAGS.ETNA_LVL_UP] == 1) addButton(8, "Etna 2UP", Etna2ndLvLUp);
		if (flags[kFLAGS.ETNA_DEFEATS_COUNTER] >= 1 && flags[kFLAGS.ETNA_LVL_UP] == 2) addButton(8, "Etna 3UP", Etna3rdLvLUp);
		if (flags[kFLAGS.ETNA_DEFEATS_COUNTER] >= 1 && flags[kFLAGS.ETNA_LVL_UP] == 3) addButton(8, "Etna 4UP", Etna4thLvLUp);
		if (flags[kFLAGS.ETNA_DEFEATS_COUNTER] >= 1 && flags[kFLAGS.ETNA_LVL_UP] == 4) addButton(8, "Etna 5UP", Etna5thLvLUp);
		if (flags[kFLAGS.ETNA_DEFEATS_COUNTER] >= 1 && flags[kFLAGS.ETNA_LVL_UP] == 5) addButton(8, "Etna 6UP", Etna6thLvLUp);
		if (flags[kFLAGS.ETNA_DEFEATS_COUNTER] >= 1 && flags[kFLAGS.ETNA_LVL_UP] == 6) addButton(8, "Etna 7UP", Etna7thLvLUp);
		if (flags[kFLAGS.EMBER_LVL_UP] >= 1) addButton(10, "Ember DeLvL", EmberTestDeLvL);
		if (flags[kFLAGS.ISABELLA_LVL_UP] >= 1) addButton(11, "Isabella DeLvL", IsabellaTestDeLvL);
		if (flags[kFLAGS.KIHA_LVL_UP] >= 1) addButton(12, "Kiha DeLvL", KihaTestDeLvL);
		if (flags[kFLAGS.ETNA_LVL_UP] >= 1) addButton(13, "Etna DeLvL", EtnaTestDeLvL);
		addButton(14, "Back", SoulforceCheats);
	}
	public function EmberIsabellaKiha():void {
		if (flags[kFLAGS.EMBER_HATCHED] < 1 && flags[kFLAGS.TOOK_EMBER_EGG] < 1) InstaEmberEggInCamp();
		if (flags[kFLAGS.ISABELLA_FOLLOWER_ACCEPTED] < 1) LilCocksLoverSummoning();
		if (flags[kFLAGS.KIHA_FOLLOWER] < 1) ResidentCampDragonishTsundere();
		doNext(FasterOrInstantCampNPCRecruitment);
	}
	public function InstaEmberEggInCamp():void {
		player.createKeyItem("Dragon Egg", 0, 0, 0, 0);
		flags[kFLAGS.TOOK_EMBER_EGG] = 1;
		flags[kFLAGS.EMBER_COR] = 50;
		outputText("\n\n<b>Ember Egg put in camp.</b>");
	}
	public function LilCocksLoverSummoning():void {
		flags[kFLAGS.ISABELLA_COUNTDOWN_TO_CONTRACEPTIONS] = 240;
		flags[kFLAGS.ISABELLA_AFFECTION] = 100;
		flags[kFLAGS.ISABELLA_FOLLOWER_ACCEPTED] = 1;
		flags[kFLAGS.ISABELLA_PLAINS_DISABLED] = 1;
		outputText("\n\n<b>I heard you love cows loving small cocks...so here you will get Isabella *wink wink*</b>");
	}
	public function ResidentCampDragonishTsundere():void {
		flags[kFLAGS.KIHA_AFFECTION_LEVEL] = 2;
		flags[kFLAGS.KIHA_AFFECTION] = 100;
		flags[kFLAGS.KIHA_MOVE_IN_OFFER] = 1;
		flags[kFLAGS.KIHA_FOLLOWER] = 1;
		outputText("\n\n<b>We need more...yandered dragon-like waifu. Or was it only more of Kiha?</b>");
	}
	public function KindraMemory5():void {
		flags[kFLAGS.KINDRA_LVL_UP] = 6;
		flags[kFLAGS.KINDRA_FOLLOWER] = 1;
		flags[kFLAGS.KINDRA_AFFECTION] = 5;
		outputText("\n\n<b>Kindra... and everything is clear.</b>");
		doNext(FasterOrInstantCampNPCRecruitment);
	}
	public function SuccubusishMantioreOnLeash():void {
		flags[kFLAGS.ETNA_AFFECTION] = 80;
		flags[kFLAGS.ETNA_FOLLOWER] = 2;
		flags[kFLAGS.ETNA_DAILY_VENOM_VIAL] = 0;
		outputText("\n\n<b>Watch for Etna is in da hous... err camp.</b>");
		doNext(FasterOrInstantCampNPCRecruitment);
	}
	public function Ember1stLvLUp():void {
		flags[kFLAGS.EMBER_DEFEATS_COUNTER] = 0;
		flags[kFLAGS.EMBER_LVL_UP] = 1;
		outputText("\n\n<b>Ember 1st LvL-Up!!!</b>");
		doNext(FasterOrInstantCampNPCRecruitment);
	}
	public function Ember2ndLvLUp():void {
		flags[kFLAGS.EMBER_DEFEATS_COUNTER] = 0;
		flags[kFLAGS.EMBER_LVL_UP] = 2;
		outputText("\n\n<b>Ember 2nd LvL-Up!!!</b>");
		doNext(FasterOrInstantCampNPCRecruitment);
	}
	public function Ember3rdLvLUp():void {
		flags[kFLAGS.EMBER_DEFEATS_COUNTER] = 0;
		flags[kFLAGS.EMBER_LVL_UP] = 3;
		outputText("\n\n<b>Ember 3rd LvL-Up!!!</b>");
		doNext(FasterOrInstantCampNPCRecruitment);
	}
	public function Ember4thLvLUp():void {
		flags[kFLAGS.EMBER_DEFEATS_COUNTER] = 0;
		flags[kFLAGS.EMBER_LVL_UP] = 4;
		outputText("\n\n<b>Ember 4th LvL-Up!!!</b>");
		doNext(FasterOrInstantCampNPCRecruitment);
	}
	public function Ember5thLvLUp():void {
		flags[kFLAGS.EMBER_DEFEATS_COUNTER] = 0;
		flags[kFLAGS.EMBER_LVL_UP] = 5;
		outputText("\n\n<b>Ember 5th LvL-Up!!!</b>");
		doNext(FasterOrInstantCampNPCRecruitment);
	}
	public function Ember6thLvLUp():void {
		flags[kFLAGS.EMBER_DEFEATS_COUNTER] = 0;
		flags[kFLAGS.EMBER_LVL_UP] = 6;
		outputText("\n\n<b>Ember 6th LvL-Up!!!</b>");
		doNext(FasterOrInstantCampNPCRecruitment);
	}
	public function Ember7thLvLUp():void {
		flags[kFLAGS.EMBER_DEFEATS_COUNTER] = 0;
		flags[kFLAGS.EMBER_LVL_UP] = 7;
		outputText("\n\n<b>Ember 7th LvL-Up!!!</b>");
		doNext(FasterOrInstantCampNPCRecruitment);
	}
	public function EmberTestDeLvL():void {
		flags[kFLAGS.EMBER_LVL_UP]--;
		outputText("\n\n<b>Ember been De-LvL'd!!!</b>");
		doNext(FasterOrInstantCampNPCRecruitment);
	}
	public function Isabella1stLvLUp():void {
		flags[kFLAGS.ISABELLA_DEFEATS_COUNTER] = 0;
		flags[kFLAGS.ISABELLA_LVL_UP] = 1;
		outputText("\n\n<b>Isabella 1st LvL-Up!!!</b>");
		doNext(FasterOrInstantCampNPCRecruitment);
	}
	public function Isabella2ndLvLUp():void {
		flags[kFLAGS.ISABELLA_DEFEATS_COUNTER] = 0;
		flags[kFLAGS.ISABELLA_LVL_UP] = 2;
		outputText("\n\n<b>Isabella 2nd LvL-Up!!!</b>");
		doNext(FasterOrInstantCampNPCRecruitment);
	}
	public function Isabella3rdLvLUp():void {
		flags[kFLAGS.ISABELLA_DEFEATS_COUNTER] = 0;
		flags[kFLAGS.ISABELLA_LVL_UP] = 3;
		outputText("\n\n<b>Isabella 3rd LvL-Up!!!</b>");
		doNext(FasterOrInstantCampNPCRecruitment);
	}
	public function Isabella4thLvLUp():void {
		flags[kFLAGS.ISABELLA_DEFEATS_COUNTER] = 0;
		flags[kFLAGS.ISABELLA_LVL_UP] = 4;
		outputText("\n\n<b>Isabella 4th LvL-Up!!!</b>");
		doNext(FasterOrInstantCampNPCRecruitment);
	}
	public function Isabella5thLvLUp():void {
		flags[kFLAGS.ISABELLA_DEFEATS_COUNTER] = 0;
		flags[kFLAGS.ISABELLA_LVL_UP] = 5;
		outputText("\n\n<b>Isabella 5th LvL-Up!!!</b>");
		doNext(FasterOrInstantCampNPCRecruitment);
	}
	public function Isabella6thLvLUp():void {
		flags[kFLAGS.ISABELLA_DEFEATS_COUNTER] = 0;
		flags[kFLAGS.ISABELLA_LVL_UP] = 6;
		outputText("\n\n<b>Isabella 6th LvL-Up!!!</b>");
		doNext(FasterOrInstantCampNPCRecruitment);
	}
	public function Isabella7thLvLUp():void {
		flags[kFLAGS.ISABELLA_DEFEATS_COUNTER] = 0;
		flags[kFLAGS.ISABELLA_LVL_UP] = 7;
		outputText("\n\n<b>Isabella 7th LvL-Up!!!</b>");
		doNext(FasterOrInstantCampNPCRecruitment);
	}
	public function IsabellaTestDeLvL():void {
		flags[kFLAGS.ISABELLA_LVL_UP]--;
		outputText("\n\n<b>Isabella been De-LvL'd!!!</b>");
		doNext(FasterOrInstantCampNPCRecruitment);
	}
	public function Kiha1stLvLUp():void {
		flags[kFLAGS.KIHA_DEFEATS_COUNTER] = 0;
		flags[kFLAGS.KIHA_LVL_UP] = 1;
		outputText("\n\n<b>Kiha 1st LvL-Up!!!</b>");
		doNext(FasterOrInstantCampNPCRecruitment);
	}
	public function Kiha2ndLvLUp():void {
		flags[kFLAGS.KIHA_DEFEATS_COUNTER] = 0;
		flags[kFLAGS.KIHA_LVL_UP] = 2;
		outputText("\n\n<b>Kiha 2nd LvL-Up!!!</b>");
		doNext(FasterOrInstantCampNPCRecruitment);
	}
	public function Kiha3rdLvLUp():void {
		flags[kFLAGS.KIHA_DEFEATS_COUNTER] = 0;
		flags[kFLAGS.KIHA_LVL_UP] = 3;
		outputText("\n\n<b>Kiha 3rd LvL-Up!!!</b>");
		doNext(FasterOrInstantCampNPCRecruitment);
	}
	public function Kiha4thLvLUp():void {
		flags[kFLAGS.KIHA_DEFEATS_COUNTER] = 0;
		flags[kFLAGS.KIHA_LVL_UP] = 4;
		outputText("\n\n<b>Kiha 4th LvL-Up!!!</b>");
		doNext(FasterOrInstantCampNPCRecruitment);
	}
	public function Kiha5thLvLUp():void {
		flags[kFLAGS.KIHA_DEFEATS_COUNTER] = 0;
		flags[kFLAGS.KIHA_LVL_UP] = 5;
		outputText("\n\n<b>Kiha 5th LvL-Up!!!</b>");
		doNext(FasterOrInstantCampNPCRecruitment);
	}
	public function Kiha6thLvLUp():void {
		flags[kFLAGS.KIHA_DEFEATS_COUNTER] = 0;
		flags[kFLAGS.KIHA_LVL_UP] = 6;
		outputText("\n\n<b>Kiha 6th LvL-Up!!!</b>");
		doNext(FasterOrInstantCampNPCRecruitment);
	}
	public function Kiha7thLvLUp():void {
		flags[kFLAGS.KIHA_DEFEATS_COUNTER] = 0;
		flags[kFLAGS.KIHA_LVL_UP] = 7;
		outputText("\n\n<b>Kiha 7th LvL-Up!!!</b>");
		doNext(FasterOrInstantCampNPCRecruitment);
	}
	public function KihaTestDeLvL():void {
		flags[kFLAGS.KIHA_LVL_UP]--;
		outputText("\n\n<b>Kiha been De-LvL'd!!!</b>");
		doNext(FasterOrInstantCampNPCRecruitment);
	}
	public function Kindra1stLvLUp():void {
		flags[kFLAGS.KINDRA_DEFEATS_COUNTER] = 0;
		flags[kFLAGS.KINDRA_LVL_UP] = 7;
		outputText("\n\n<b>Kindra 1st LvL-Up!!!</b>");
		doNext(FasterOrInstantCampNPCRecruitment);
	}
	public function Kindra2ndLvLUp():void {
		flags[kFLAGS.KINDRA_DEFEATS_COUNTER] = 0;
		flags[kFLAGS.KINDRA_LVL_UP] = 8;
		outputText("\n\n<b>Kindra 2nd LvL-Up!!!</b>");
		doNext(FasterOrInstantCampNPCRecruitment);
	}
	public function Kindra3rdLvLUp():void {
		flags[kFLAGS.KINDRA_DEFEATS_COUNTER] = 0;
		flags[kFLAGS.KINDRA_LVL_UP] = 9;
		outputText("\n\n<b>Kindra 3rd LvL-Up!!!</b>");
		doNext(FasterOrInstantCampNPCRecruitment);
	}
	public function KindraTestDeLvL():void {
		flags[kFLAGS.KINDRA_LVL_UP]--;
		outputText("\n\n<b>Kindra been De-LvL'd!!!</b>");
		doNext(FasterOrInstantCampNPCRecruitment);
	}
	public function Etna1stLvLUp():void {
		flags[kFLAGS.ETNA_DEFEATS_COUNTER] = 0;
		flags[kFLAGS.ETNA_LVL_UP] = 1;
		outputText("\n\n<b>Etna 1st LvL-Up!!!</b>");
		doNext(FasterOrInstantCampNPCRecruitment);
	}
	public function Etna2ndLvLUp():void {
		flags[kFLAGS.ETNA_DEFEATS_COUNTER] = 0;
		flags[kFLAGS.ETNA_LVL_UP] = 2;
		outputText("\n\n<b>Etna 2nd LvL-Up!!!</b>");
		doNext(FasterOrInstantCampNPCRecruitment);
	}
	public function Etna3rdLvLUp():void {
		flags[kFLAGS.ETNA_DEFEATS_COUNTER] = 0;
		flags[kFLAGS.ETNA_LVL_UP] = 3;
		outputText("\n\n<b>Etna 3rd LvL-Up!!!</b>");
		doNext(FasterOrInstantCampNPCRecruitment);
	}
	public function Etna4thLvLUp():void {
		flags[kFLAGS.ETNA_DEFEATS_COUNTER] = 0;
		flags[kFLAGS.ETNA_LVL_UP] = 4;
		outputText("\n\n<b>Etna 4th LvL-Up!!!</b>");
		doNext(FasterOrInstantCampNPCRecruitment);
	}
	public function Etna5thLvLUp():void {
		flags[kFLAGS.ETNA_DEFEATS_COUNTER] = 0;
		flags[kFLAGS.ETNA_LVL_UP] = 5;
		outputText("\n\n<b>Etna 5th LvL-Up!!!</b>");
		doNext(FasterOrInstantCampNPCRecruitment);
	}
	public function Etna6thLvLUp():void {
		flags[kFLAGS.ETNA_DEFEATS_COUNTER] = 0;
		flags[kFLAGS.ETNA_LVL_UP] = 6;
		outputText("\n\n<b>Etna 6th LvL-Up!!!</b>");
		doNext(FasterOrInstantCampNPCRecruitment);
	}
	public function Etna7thLvLUp():void {
		flags[kFLAGS.ETNA_DEFEATS_COUNTER] = 0;
		flags[kFLAGS.ETNA_LVL_UP] = 7;
		outputText("\n\n<b>Etna 7th LvL-Up!!!</b>");
		doNext(FasterOrInstantCampNPCRecruitment);
	}
	public function EtnaTestDeLvL():void {
		flags[kFLAGS.ETNA_LVL_UP]--;
		outputText("\n\n<b>Etna been De-LvL'd!!!</b>");
		doNext(FasterOrInstantCampNPCRecruitment);
	}
	public function EquipmentMenu(page:int = 1):void {
		menu();
		if (page == 1) {
			addButton(0, "Rap. Perk", AddRapPerk).hint("Add Raphael Rapier Perk and 1 Dragon Rapier.  USE only ONCE to not break the game!");
			addButton(1, "Sky Pearl", AddSkyPoisonPearl).hint("Add 1 Sky Poison Pearl.");
			addButton(2, "CatONIneTWhip", AddCatONineTailWhip).hint("Add 1 Bastet Whip.");
			addButton(3, "NineTailWhip", AddNineTailWhip).hint("Add 1 Nine Tail Whip.");
			addButton(4, "DualLAxes", AddDualMinoAxes).hint("Add 1 pair of Large Axes.");
			addButton(5, "UH Ayo Arm", AddUltraHeavyAyoArmor).hint("Add 1 Ultra heavy Ayo Armor for testing purposes.");
			addButton(6, "AncientConduit", AddAncientConduit).hint("Add 1 Ancient Conduit.");
			addButton(7, "HB Mech", AddHBMech).hint("Add 1 Howling Banshee Mech for testing purposes.");
			addButton(8, "GobMechPrime", AddGoblinMechPrime).hint("Add 1 Goblin Mech Prime for testing purposes.");
			addButton(9, "GiantSlayerMech", AddGiantSlayerMech).hint("Add 1 Giant Slayer Mech for testing purposes.");
			addButton(10, "E. Tome", AddTheElementalistsTome).hint("Add 1 Elementalist’s Tome.");
			addButton(11, "Evelyn", AddTheEvelyn).hint("Add 1 Evelyn Crossbow.");
			addButton(12, "InqTome", AddTheInquisitorsTome).hint("Add 1 Inquisitor's Tome.");
			addButton(13, "-2-", EquipmentMenu, page + 1);
			addButton(14, "Back", SoulforceCheats);
		}
		if (page == 2)  {
			//0
			//1
			//2
			//3
			//4
			//5
			//6
			addButton(7, "BerserkerSet", AddTheBBS).hint("Add set of items for Berserker set.");//7
			addButton(8, "CheckWeapon", TestWeaponType).hint("Detect Weapon Type Equipped for sprite and battle testing.");
			addButton(9, "Ascensus", AddTheStaffs).hint("Add set of items for Ascensus.");
			addButton(10, "YODrops", AddYukiOnnaStuff).hint("Add both Yuki Onna equipment drops for testing purposes.");
			addButton(11, "SpikeShields", AddSpikedShields).hint("Add set of two spiked shields of various sizes and weight for testing purposes.");
			addButton(12, "MatrixArmory1", AddTheSeerHairpinAndCo).hint("Adds: 1 Eldritch Staff, 1 master Gloves, 1 Gnoll Throwing Axes, 1 Hodr's Bow, 1 Truestrike Sword, 1 Sceptre of Command, 1 Demonic Scythe, 1 Seer's Hairpin, Sakura Petal Kimono, Oni bead necklace");
			addButton(13, "-1-", EquipmentMenu, page - 1);
			addButton(14, "Back", SoulforceCheats);
		}
	}
	public function AddTheBBS():void {
		outputText("\n\n<b>(Gained set of items to make berseker set!)</b>\n\n");
		inventory.takeItem(armors.BESTBLA, AddTheBBS1);
	}
	public function AddTheBBS1():void {
		outputText("\n\n");
		inventory.takeItem(headjewelries.BESTBLAA, curry(EquipmentMenu, 2));
	}
	public function NonEquipmentMenu(page:int = 1):void {
		menu();
		if (page == 1) {
			addButton(0, "Fox Jewel", AddFoxJewel).hint("Add 1 Fox Jewel.");
			addButton(1, "CDI", AddCurrentDebugItem).hint("Add 1 Gun.");
			addButton(2, "TrollFig", AddTrollFig).hint("Add 1 Troll Fig.");
			addButton(3, "CyclopTF", AddEyedrop).hint("Add 1 cyclop TF.");
			addButton(4, "BarometzTF", AddHornedFruit).hint("Add 1 Barometz TF.");
			addButton(5, "ALICORN", AddAlicornium).hint("Add 1 Alicornium.");
			addButton(6, "D.Fruit", AddDisplacerFruit).hint("Add 1 Displacer Fruit.");
			addButton(7, "AbyssalSTooth", AddAbyssalSharkTooth).hint("Add 1 Abyssal Shark Tooth.");
			addButton(8, "DarkElfTF", AddDarkFaeEarShapedPlant).hint("Add 1 Dark Fae ear shaped plant.");
			addButton(9, "Lethicite", AddLethicite);
			addButton(10, "SBMan", AddSoulBlastManual).hint("Add 1 Soul Blast manual.");
			addButton(11, "E.Ichor", AddEIchor).hint("Add 1 E.Ichor.");
			addButton(12, "-2-", NonEquipmentMenu, page + 1);
			addButton(13, "-3-", NonEquipmentMenu, page + 2);
			addButton(14, "Back", SoulforceCheats);
		}
		if (page == 2) {
			addButton(0, "SkybornSeed", AddSkybornSeed).hint("Add 1 Skyborn Seed.");
			addButton(1, "F.Fish", AddFreshFish).hint("Add 1 Fresh Fish.");
			addButton(2, "BehemothCum", AddBehemothCum).hint("Add 1 bottle of Behemoth Cum.");
			addButton(3, "TGOGossamer", AddThickGreenOnnaGossamer).hint("Add 1 Thick Green Onna Gossamer.");
			addButton(4, "Desert Berry", AddDesertBerry).hint("Add 1 werefox TF.");
			addButton(5, "Enigmanium", AddEnigmanium).hint("Add 1 vial of Enigmanium.");
			addButton(6, "dragonshit", AddDragonShit).hint("Add dragon stuff for jabberwocky test. Plus 1 Krampus TF item.");
			addButton(7, "Naga Oils", AddGorgonOil).hint("Add 1 vial of Gorgon, Vouivre and Couatl Oil.");
			addButton(8, "VT RV WF", AddVoltageTopaz).hint("Add 1 Voltage Topaz, 1 vial of Red Blood (Bat TF) and 1 Wonder Fruit.");
			addButton(9, "DSJ HS FSS", AddDarkSlimeJelly).hint("Add 1 Dark Slime Jelly, 1 Hydra Scale and 1 Fire Snail Saliva.");
			addButton(10, "Fafnir tear", AddFTear).hint("Add 1 Fafnir tear (Frost wyrm TF).");
			addButton(11, "Midnight gossamer", AddGossa).hint("Add 1 Midnight Gossamer.");
			addButton(12, "-1-", NonEquipmentMenu, page - 1);
			addButton(13, "-3-", NonEquipmentMenu, page + 1);
			addButton(14, "Back", SoulforceCheats);
		}
		if (page == 3) {
			addButton(0, "CrimsonJade", AddCrimsonJade).hint("Add 1 Crimson Jade.");
			addButton(1, "R.Manuscript", AddRedManuscript).hint("Add 1 Red Manuscript.");
			addButton(2, "White B.", AddWhiteBook).hint("Add 1 White Book.");
			addButton(3, "Black B.", AddBlackBook).hint("Add 1 Black Book.");
			addButton(4, "Grey B.", AddGreyBook).hint("Add 1 Grey Book.");
			addButton(5, "V.D.ARC", AddVeryDilutedArcaneRegenConcotion).hint("Add 1 very diluted Arcane Regen Concotion.");
			addButton(6, "D.ARC", AddDilutedArcaneRegenConcotion).hint("Add 1 diluted Arcane Regen Concotion.");
			addButton(7, "A.R.CON", AddArcaneRegenConcotion).hint("Add 1 Arcane Regen Concotion.");
			addButton(8, consumables.METHIRC.shortName, addConsumable, consumables.METHIRC).hint("Add 1 " + consumables.METHIRC.longName + ".");
			addButton(9, consumables.P_M_CUM.shortName, addConsumable, consumables.P_M_CUM).hint("Add 1 " + consumables.P_M_CUM.longName + ".");
			addButton(10, "E.Pearls", AddThePearls).hint("Add all three Elemental Pearls.");
			addButton(11, consumables.VAMPBLD.shortName, addConsumable, consumables.VAMPBLD).hint("Add 1 " + consumables.VAMPBLD.longName + ".");
			addButton(12, "-1-", NonEquipmentMenu, page - 2);
			addButton(13, "-2-", NonEquipmentMenu, page - 1);
			addButton(14, "Back", SoulforceCheats);
		}
	}
	
	public function AddLethicite():void {
		menu();
		addButton(0, "Lethicite1", AddLethicite1).hint("Add 1 (light coooked) Lethicite.");
		addButton(1, "Lethicite2", AddLethicite2).hint("Add 1 (medium coooked) Lethicite.");
		addButton(2, "Lethicite3", AddLethicite3).hint("Add 1 (heavy coooked) Lethicite.");
		addButton(3, "Lethicite4", AddLethicite4).hint("Add 1 (super heavy coooked) Lethicite.");
		addButton(14, "Back", NonEquipmentMenu);
	}

	private function addConsumable(consumable: Consumable): void {
		outputText("\n\n<b>(Gained 1 " + consumable.longName + "!)</b>\n\n");
		inventory.takeItem(consumable, curry(NonEquipmentMenu, 3));
	}

	public function MaterialMenu(page:int = 1):void {
		menu();
		if (page == 1) {
			addButton(0, "Wood", AddWood).hint("Add 100 Wood (game not check for limits so not go overboard with using this cheat).");
			addButton(1, "Nails", AddNail).hint("Add 50 Nails (game not check for limits so not go overboard with using this cheat).");
			addButton(2, "Stone", AddStone).hint("Add 100 Stone (game not check for limits so not go overboard with using this cheat).");
			addButton(3, "MetalPieces", AddMetalPieces).hint("Add 50 Metal Pieces (game not check for limits so not go overboard with using this cheat).");
			addButton(4, "SpiderSilk", AddSpiderSilk).hint("Add 1 Spider Silk.");
			addButton(5, "Ebonbloom", AddEbonbloom).hint("Add 1 Ebonbloom.");
			addButton(6, "WorldTreeB.", AddWorldTreeBranch).hint("Add 1 World Tree Branch.");
			addButton(7, "ChitinShard", AddBeeChitin).hint("Add 1 Chitin shard.");
			addButton(8, "GreenGel", AddGreenGel).hint("Add 1 Green Gel.");
			addButton(9, "DragonScale", AddDragonscale).hint("Add 1 Dragonscale.");
			addButton(10, "S.Shard", AddShard).hint("Add 1 S.Shard.");//addButton(10, "", ).hint("Add 1 .");
			addButton(11, "HEALHERB", AddHerb).hint("Add 1 HEALHERB.");
			addButton(12, "Copp/Tin/Iron", AddCooperTinIronOre).hint("Add 1 Cooper, Tin and Iron ore.");
			addButton(13, "-2-", MaterialMenu, page + 1);
			addButton(14, "Back", SoulforceCheats);
		}
		if (page == 2) {
			addButton(0, "Skymetal", AddSkymetalOre).hint("Add 1 Skymetal Ore.");
			addButton(1, "Moonstone", AddMoonstone).hint("Add 1 Moonstone.");
			addButton(2, "Orichalcum", AddOrichalcumOre).hint("Add 1 Orichalcum.");
			addButton(3, "Mithral", AddMithralOre).hint("Add 1 Mithral.");
			addButton(4, "Adamantine", AddAdamantineOre).hint("Add 1 Adamantine.");
			addButton(5, "E.Shard", AddElementalShard).hint("Add 1 E.Shard.");//addButton(5, "", ).hint("Add 1 .");
			addButton(6, "UnicornHair", AddUnicornHair).hint("Add 1 Unicorn Hair.");
			addButton(7, "GolemCore", AddGolemCore).hint("Add 1 Golem Core.");
			addButton(8, "Mechanism", AddMechanism).hint("Add 1 Mechanism.");
			addButton(9, "EnergyCore", AddEnergyCore).hint("Add 1 Energy Core.");
			addButton(10, "F.Imp S.", AddFeralImpSkull).hint("Add 1 Feral Imp Skull.");
			addButton(11, "MetShoTom", AddMeteorShowerTome).hint("Add 1 Meteor Shower tome.");
			addButton(12, "PolMidScr", AddPolarMidnightScroll).hint("Add 1 Polar Midnight scroll.");
			addButton(13, "-1-", MaterialMenu, page - 1);
			addButton(14, "Back", SoulforceCheats);
		}
	}
	public function enemiesMenu():void {
		var buttons:ButtonDataList = new ButtonDataList();
		menu();
		
		buttons.add("Overseer", curry(fightMonster, OmnibusOverseer), "Test Fight against Omnibus Overseer");
		buttons.add("Sand Mother", FightSandMother, "Test Fight against Sand Mother");
		buttons.add("Zetaz", curry(fightMonster, Zetaz), "Test Fight against Zetaz");
		buttons.add("Incels", curry(fightMonster, Incels), "Test Fight against Incels");
		buttons.add("SuccGard", FightSuccubusGardener, "Test fight with Succubus Gardener. (Also it will glitch right after fight so not start this fight if you got unsaved progress that you not wanna loose as only way to handle post fight glitch is restarting game)");
		buttons.add("Lethice", FightLethice, "Test Fight against Lethice");
		buttons.add("Marae", FightMarae, "Test fight with Marae (depending on game stage she can be buffed or unbuffed).");
		buttons.add("The Dummy", FightTheDummy, "Test Fight against The Dummy");
		buttons.add("FightForPearl", FightForPearl, "Test fight to get Sky Poison Pearl legally (aside we cheat to start fight)");
		buttons.add("B.Monke", FightWaizAbi, "You not even want to let the innocent bimbo monke free? <i>*sigh*</i>");
		if (player.level >= 45) buttons.add("Oculicorn", FightIridesian, "Test fight with Oculicorn.");
		buttons.add("Draculina", curry(fightMonster, Draculina), "Test Fight against Draculina");
		buttons.add("GothGirl", FightLilith, "Fight with devilish cute goth girl.");
		buttons.add("Sonya", FightSonya, "Test fight with Sonya.");
		buttons.add("RyuBi", FightRyuBi, "Test fight with RyuBi.");
		buttons.add("Galia", FightGalia, "Test fight with Galia.");
		buttons.add("ChaosChimera", FightChaosChimera, "Test fight with Chaos Chimera.");
		buttons.add("AnotSucc", FightCarrera, "Fight with probably another succubus out there...");
		buttons.add("Aria", FightAria, "Test fight with melkie huntress Aria.");
		buttons.add("SomeMalikore", FightRandomnMalikore, "Test fight with some malikore.");
		buttons.add("Pierce", FightPierce, "Test fight with Pierce.");
		buttons.add("LvLUP Eva", LvLUPEva, "LvL UP forcefully Evangeline for testing purpose up to the limit.");
		buttons.add("DELvL Eva", DELvLEva, "DE LvL forcefully Evangeline for testing purpose down toward the lvl 12.");
		buttons.add("LvLUP Aurora", LvLUPAurora, "LvL UP forcefully Aurora for testing purpose up to the limit.");
		buttons.add("DELvL Aurora", DELvLAurora, "DE LvL forcefully Aurora for testing purpose down toward the lvl 1.");
		submenu(buttons, SoulforceCheats, 0, false);
	}

	public function AddRapPerk():void {
		flags[kFLAGS.RAPHAEL_RAPIER_TRANING] = 4;
		player.createPerk(PerkLib.RapierTraining, 0, 0, 0, 0);
		outputText("\n\n<b>(Gained Perk: Rapier Training and 1 Dragon Rapier!)</b>\n\n");
		inventory.takeItem(weapons.DRAPIER, curry(EquipmentMenu, 1));
	}
	public function AddSkyPoisonPearl():void {
		outputText("\n\n<b>(Gained 1 Sky Poison Pearl!)</b>\n\n");
		inventory.takeItem(consumables.SPPEARL, curry(EquipmentMenu, 1));
	}
	public function AddCatONineTailWhip():void {
		outputText("\n\n<b>(Gained 1 Bastet Whip!)</b>\n\n");
		inventory.takeItem(weapons.CNTWHIP, curry(EquipmentMenu, 1));
	}
	public function AddNineTailWhip():void {
		outputText("\n\n<b>(Gained 1 Nine Tail Whip!)</b>\n\n");
		inventory.takeItem(weapons.NTWHIP, curry(EquipmentMenu, 1));
	}
	public function AddDualMinoAxes():void {
		outputText("\n\n<b>(Gained 1 pair of Large Axes!)</b>\n\n");
		inventory.takeItem(weapons.DL_AXE_, curry(EquipmentMenu, 1));
	}
	public function AddAncientConduit():void {
		outputText("\n\n<b>(Gained 1 Ancient Conduit!)</b>\n\n");
		inventory.takeItem(shields.ANC_CON, curry(EquipmentMenu, 1));
	}
	public function AddUltraHeavyAyoArmor():void {
		outputText("\n\n<b>(Gained 1 Ultra Heavy Ayo Armor!)</b>\n\n");
		inventory.takeItem(armors.UHAYOARM, curry(EquipmentMenu, 1));
	}
	public function AddHBMech():void {
		outputText("\n\n<b>(Gained 1 Howling Banshee Mech!)</b>\n\n");
		inventory.takeItem(vehicles.HB_MECH, curry(EquipmentMenu, 1));
	}
	public function AddGoblinMechPrime():void {
		outputText("\n\n<b>(Gained 1 Goblin Mech Prime!)</b>\n\n");
		inventory.takeItem(vehicles.GOBMPRI, curry(EquipmentMenu, 1));
	}
	public function AddGiantSlayerMech():void {
		outputText("\n\n<b>(Gained 1 Giant Slayer Mech!)</b>\n\n");
		inventory.takeItem(vehicles.GS_MECH, curry(EquipmentMenu, 1));
	}
	public function AddTheElementalistsTome():void {
		outputText("\n\n<b>(Gained 1 Elementalist’s Tome!)</b>\n\n");
		inventory.takeItem(weaponsrange.E_TOME_, curry(EquipmentMenu, 1));
	}
	public function AddTheEvelyn():void {
		outputText("\n\n<b>(Gained 1 Evelyn Crossbow!)</b>\n\n");
		inventory.takeItem(weaponsrange.EVELYN_, curry(EquipmentMenu, 1));
	}
	public function AddTheInquisitorsTome():void {
		outputText("\n\n<b>(Gained 1 Inquisitor's Tome!)</b>\n\n");
		inventory.takeItem(weaponsrange.I_TOME_, curry(EquipmentMenu, 1));
	}
	public function AddTheStaffs():void {
		outputText("\n\n<b>(Gained set of items to make Ascensus!)</b>\n\n");
		inventory.takeItem(useables.TBAPLAT, AddTheStaffs1);
	}
	public function AddTheStaffs1():void {
		outputText("\n\n");
		inventory.takeItem(useables.DBAPLAT, AddTheStaffs2);
	}
	public function AddTheStaffs2():void {
		outputText("\n\n");
		inventory.takeItem(weapons.W_STAFF, curry(EquipmentMenu, 2));
	}
	public function AddYukiOnnaStuff():void {
		outputText("\n\n<b>(Gained 1st Yuki Onna item!)</b>\n\n");
		inventory.takeItem(armors.BLIZZ_K, AddYukiOnnaStuff2);
	}
	public function AddYukiOnnaStuff2():void {
		outputText("\n\n<b>(Gained 2nd Yuki Onna item!)</b>\n\n");
		inventory.takeItem(headjewelries.SNOWFH, curry(EquipmentMenu, 2));
	}
	public function AddSpikedShields():void {
		outputText("\n\n<b>(Gained Heavy Spiked Shield!)</b>\n\n");
		inventory.takeItem(shields.SPIH_SH, AddSpikedShields2);
	}
	public function AddSpikedShields2():void {
		outputText("\n\n<b>(Gained Massive Spiked Shield!)</b>\n\n");
		inventory.takeItem(shields.SPIM_SH, curry(EquipmentMenu, 2));
	}
	public function AddTheSeerHairpinAndCo():void {
		outputText("\n\n<b>(Gained 1 Eldritch Staff!)</b>\n\n");
		inventory.takeItem(weapons.E_STAFF, AddTheSeerHairpinAndCo1);
	}
	public function AddTheSeerHairpinAndCo1():void {
		outputText("\n\n<b>(Gained 1 Master Gloves!)</b>\n\n");
		inventory.takeItem(weapons.MASTGLO, AddTheSeerHairpinAndCo2);
	}
	public function AddTheSeerHairpinAndCo2():void {
		outputText("\n\n<b>(Gained 1 Gnoll Throwing Axes!)</b>\n\n");
		inventory.takeItem(weaponsrange.GTHRAXE, AddTheSeerHairpinAndCo3);
	}
	public function AddTheSeerHairpinAndCo3():void {
		outputText("\n\n<b>(Gained 1 Hodr's Bow!)</b>\n\n");
		inventory.takeItem(weaponsrange.BOWHODR, AddTheSeerHairpinAndCo4);
	}
	public function AddTheSeerHairpinAndCo4():void {
		outputText("\n\n<b>(Gained 1 Sceptre of Command!)</b>\n\n");
		inventory.takeItem(weapons.SCECOMM, AddTheSeerHairpinAndCo5);
	}
	public function AddTheSeerHairpinAndCo5():void {
		outputText("\n\n<b>(Gained 1 Truestrike Sword!)</b>\n\n");
		inventory.takeItem(weapons.TRSTSWO, AddTheSeerHairpinAndCo6);
	}
	public function AddTheSeerHairpinAndCo6():void {
		outputText("\n\n<b>(Gained 1 Demonic Scythe!)</b>\n\n");
		inventory.takeItem(weapons.DEMSCYT, AddTheSeerHairpinAndCo7);
	}
	public function AddTheSeerHairpinAndCo7():void {
		outputText("\n\n<b>(Gained 1 Seer's Hairpin!)</b>\n\n");
		inventory.takeItem(headjewelries.SEERPIN, AddTheSeerHairpinAndCo8);
	}
	public function AddTheSeerHairpinAndCo8():void {
		outputText("\n\n<b>(Gained 1 Sakura Petal Kimono!)</b>\n\n");
		inventory.takeItem(armors.SPKIMO, AddTheSeerHairpinAndCo9);
	}
	public function AddTheSeerHairpinAndCo9():void {
		outputText("\n\n<b>(Gained 1 Oni bead necklace!)</b>\n\n");
		inventory.takeItem(necklaces.OBNECK, curry(EquipmentMenu, 2));
	}

	public function AddFoxJewel():void {
		outputText("\n\n<b>(Gained 1 Fox Jewel!)</b>\n\n");
		inventory.takeItem(consumables.FOXJEWL, curry(NonEquipmentMenu, 1));
	}
	public function AddFreshFish():void {
		outputText("\n\n<b>(Gained 1 Fresh Fish!)</b>\n\n");
		inventory.takeItem(consumables.FREFISH, curry(NonEquipmentMenu, 2));
	}
	public function AddTrollFig():void {
		outputText("\n\n<b>(Gained 1 Troll Fig!)</b>\n\n");
		inventory.takeItem(consumables.TROLFIG, curry(NonEquipmentMenu, 1));
	}
	public function AddEyedrop():void {
		outputText("\n\n<b>(Gained 1 Cyclop TF)</b>\n\n");
		inventory.takeItem(consumables.EYEDROP, curry(NonEquipmentMenu, 1));
	}
	public function AddHornedFruit():void {
		outputText("\n\n<b>(Gained 1 Barometz TF)</b>\n\n");
		inventory.takeItem(consumables.HORNFRU, curry(NonEquipmentMenu, 1));
	}
	public function AddDesertBerry():void {
		outputText("\n\n<b>(Gained 1 Werefox TF)</b>\n\n");
		inventory.takeItem(consumables.DESERTB, curry(NonEquipmentMenu, 2));
	}
	public function AddVoltageTopaz():void {
		outputText("\n\n<b>(Gained 1 Voltage Topaz!)</b>\n\n");
		inventory.takeItem(consumables.VOLTTOP, AddRedBlood);
	}
	public function AddDragonShit():void {
		outputText("\n\n<b>(Gained 1 Dragon!)</b>\n\n");
		inventory.takeItem(consumables.DRAKHRT, AddJabbyShit);
	}
	public function AddJabbyShit():void {
		outputText("\n\n<b>(Gained 1 Jabby!)</b>\n\n");
		inventory.takeItem(consumables.JABBERS, AddKrampusShit);
	}
	public function AddKrampusShit():void {
		outputText("\n\n<b>(Gained 1 Krampus!)</b>\n\n");
		inventory.takeItem(consumables.RSLILY_, curry(NonEquipmentMenu, 2));
	}
	public function AddRedBlood():void {
		outputText("\n\n<b>(Gained 1 vial of red blood!)</b>\n\n");
		inventory.takeItem(consumables.REDVIAL, AddWonderFruit);
	}
	public function AddWonderFruit():void {
		outputText("\n\n<b>(Gained 1 Wonder Fruit!)</b>\n\n");
		inventory.takeItem(consumables.WOFRUIT, curry(NonEquipmentMenu, 2));
	}
	public function AddDarkSlimeJelly():void {
		outputText("\n\n<b>(Gained 1 Dark Slime Jelly!)</b>\n\n");
		inventory.takeItem(consumables.DSLIMEJ, AddHydraScale);
	}
	public function AddHydraScale():void {
		outputText("\n\n<b>(Gained 1 Hydra Scale!)</b>\n\n");
		inventory.takeItem(consumables.HYDRASC, AddFireSnailSaliva);
	}
	public function AddFireSnailSaliva():void {
		outputText("\n\n<b>(Gained 1 Fire Snail Saliva!)</b>\n\n");
		inventory.takeItem(consumables.FSNAILS, curry(NonEquipmentMenu, 2));
	}
	public function AddGorgonOil():void {
		outputText("\n\n<b>(Gained 1 vial of Gorgon Oil!)</b>\n\n");
		inventory.takeItem(consumables.GORGOIL, AddVouivreOil);
	}
	public function AddVouivreOil():void {
		outputText("\n\n<b>(Gained 1 vial of Vouivre Oil!)</b>\n\n");
		inventory.takeItem(consumables.VOUIOIL, AddCouatlOil);
	}
	public function AddCouatlOil():void {
		outputText("\n\n<b>(Gained 1 vial of Couatl Oil!)</b>\n\n");
		inventory.takeItem(consumables.COUAOIL, curry(NonEquipmentMenu, 2));
	}
	public function AddEnigmanium():void {
		outputText("\n\n<b>(Gained 1 vial of Enigmanium!)</b>\n\n");
		inventory.takeItem(consumables.ENIGMANIUM, curry(NonEquipmentMenu, 2));
	}
	public function AddSkelp():void {
		outputText("\n\n<b>(Gained 1 Skelp!)</b>\n\n");
		inventory.takeItem(consumables.SKELP__, curry(NonEquipmentMenu, 2));
	}
	public function AddFTear():void {
		outputText("\n\n<b>(Gained 1 Fafnir Tear!)</b>\n\n");
		inventory.takeItem(consumables.F_TEAR, curry(NonEquipmentMenu, 2));
	}
	public function AddBubble():void {
		outputText("\n\n<b>(Gained 1 Bubblegum!)</b>\n\n");
		inventory.takeItem(consumables.BUBBLEG, curry(NonEquipmentMenu, 2));
	}

	public function AddGossa():void {
		outputText("\n\n<b>(Gained 1 Midnight gossamer!)</b>\n\n");
		inventory.takeItem(consumables.M_GOSSR, curry(NonEquipmentMenu, 2));
	}

	public function AddMetalPieces():void {
		outputText("\n\n<b>(Gained 50 Metal Pieces!)</b>\n\n");
		CampStatsAndResources.MetalPieces += 50;
		statScreenRefresh();
		curry(MaterialMenu, 1);
	}
	public function AddSpiderSilk():void {
		outputText("\n\n<b>(Gained 1 Spider Silk!)</b>\n\n");
		inventory.takeItem(useables.T_SSILK, curry(MaterialMenu, 1));
	}
	public function AddBeeChitin():void {
		outputText("\n\n<b>(Gained 1 Chitin Shard!)</b>\n\n");
		inventory.takeItem(useables.B_CHITN, curry(MaterialMenu, 1));
	}
	public function AddGreenGel():void {
		outputText("\n\n<b>(Gained 1 Green Gel!)</b>\n\n");
		inventory.takeItem(useables.GREENGL, curry(MaterialMenu, 1));
	}
	public function AddDragonscale():void {
		outputText("\n\n<b>(Gained 1 Dragonscale!)</b>\n\n");
		inventory.takeItem(useables.D_SCALE, curry(MaterialMenu, 1));
	}
	public function AddShard():void {
		outputText("\n\n<b>(Gained 1 Shard!)</b>\n\n");
		inventory.takeItem(useables.S_SHARD, curry(MaterialMenu, 1));
	}
	public function AddHerb():void {
		outputText("\n\n<b>(Gained 1 Healing Herb!)</b>\n\n");
		inventory.takeItem(consumables.HEALHERB, curry(MaterialMenu, 1));
	}
	public function AddCooperTinIronOre():void {
		outputText("\n\n<b>(Gained 1 Copper Ore!)</b>\n\n");
		inventory.takeItem(useables.COP_ORE, AddCooperTinIronOre1);
	}
	public function AddCooperTinIronOre1():void {
		outputText("\n\n<b>(Gained 1 Tin Ore!)</b>\n\n");
		inventory.takeItem(useables.TIN_ORE, AddCooperTinIronOre2);
	}
	public function AddCooperTinIronOre2():void {
		outputText("\n\n<b>(Gained 1 Irno Ore!)</b>\n\n");
		inventory.takeItem(useables.IRONORE, curry(MaterialMenu, 1));
	}
	public function AddEnergyCore():void {
		outputText("\n\n<b>(Gained 1 Energy Core!)</b>\n\n");
		CampStatsAndResources.EnergyCoreResc += 1;
		statScreenRefresh();
		curry(MaterialMenu, 2);
	}
	public function AddMechanism():void {
		outputText("\n\n<b>(Gained 1 Mechanism!)</b>\n\n");
		CampStatsAndResources.MechanismResc += 1;
		statScreenRefresh();
		curry(MaterialMenu, 2);
	}
	public function AddGolemCore():void {
		outputText("\n\n<b>(Gained 1 Golem Core!)</b>\n\n");
		inventory.takeItem(useables.GOLCORE, curry(MaterialMenu, 2));
	}
	public function AddSkymetalOre():void {
		outputText("\n\n<b>(Gained 1 Skymetal Ore!)</b>\n\n");
		inventory.takeItem(useables.SKYMETA, curry(MaterialMenu, 2));
	}
	public function AddOrichalcumOre():void {
		outputText("\n\n<b>(Gained 1 Orichalcum Ore!)</b>\n\n");
		inventory.takeItem(useables.ORICHAL, curry(MaterialMenu, 2));
	}
	public function AddMithralOre():void {
		outputText("\n\n<b>(Gained 1 Mithral Ore!)</b>\n\n");
		inventory.takeItem(useables.MITHRAL, curry(MaterialMenu, 2));
	}
	public function AddAdamantineOre():void {
		outputText("\n\n<b>(Gained 1 Adamantine Ore!)</b>\n\n");
		inventory.takeItem(useables.ADAMANT, curry(MaterialMenu, 2));
	}
	public function AddMoonstone():void {
		outputText("\n\n<b>(Gained 1 Moonstone!)</b>\n\n");
		inventory.takeItem(useables.MOONSTO, curry(MaterialMenu, 2));
	}
	public function AddUnicornHair():void {
		outputText("\n\n<b>(Gained 1 Unicorn Hair!)</b>\n\n");
		inventory.takeItem(useables.UNICORNH, curry(MaterialMenu, 2));
	}
	public function AddElementalShard():void {
		outputText("\n\n<b>(Gained 1 Elemental Shard!)</b>\n\n");
		inventory.takeItem(useables.ELSHARD, curry(MaterialMenu, 2));
	}
	public function AddPolarMidnightScroll():void {
		outputText("\n\n<b>(Gained 1 Polar Midnight scroll!)</b>\n\n");
		inventory.takeItem(consumables.POL_MID, curry(MaterialMenu, 2));
	}
	public function AddMeteorShowerTome():void {
		outputText("\n\n<b>(Gained 1 Meteor Shower tome!)</b>\n\n");
		inventory.takeItem(consumables.MET_SHO, curry(MaterialMenu, 2));
	}
	public function AddFeralImpSkull():void {
		outputText("\n\n<b>(Gained 1 Feral Imp Skull!)</b>\n\n");
		inventory.takeItem(useables.FIMPSKL, curry(MaterialMenu, 2));
	}

	public function TestWeaponType():void {
		outputText("Weapon types: "+[player.weapon.isStaffType(),player.weapon.isSwordType(),player.weapon.isAxeType(),player.weapon.isMaceHammerType(),player.weapon.isSpearType(),player.weapon.isScytheType(),player.weapon.isDuelingType()].join());
	}

	public function FightTheDummy():void {
		clearOutput();
		//outputText("Entering battle with The Dummy! Enjoy ^^");
		//startCombat(new TheDummy());
		outputText("Entering battle with Minotaur! Enjoy ^^");
		startCombat(new Minotaur());
	}
	public function FightSuccubusGardener():void {
		clearOutput();
		outputText("Entering battle with Succubus Gardener! Enjoy ^^");
		startCombat(new SuccubusGardener());
	}

	public function AddThickGreenOnnaGossamer():void {
		outputText("\n\n<b>(Gained 1 Thick Green Onna Gossamer!)</b>\n\n");
		inventory.takeItem(consumables.WHITEIS, SoulforceCheats);
	}
	public function AddWhiteIceShard():void {
		outputText("\n\n<b>(Gained 1 White Ice Shard!)</b>\n\n");
		inventory.takeItem(consumables.WHITEIS, SoulforceCheats);
	}
	public function AddLeviathanSunscreen():void {
		outputText("\n\n<b>(Gained 1 Leviathan Sunscreen!)</b>\n\n");
		inventory.takeItem(consumables.LEVISUN, SoulforceCheats);
	}
	public function AddVeryDilutedArcaneRegenConcotion():void {
		outputText("\n\n<b>(Gained 1 very diluted Arcane Regen Concotion!)</b>\n\n");
		inventory.takeItem(consumables.VDARCON, curry(NonEquipmentMenu, 3));
	}
	public function AddDilutedArcaneRegenConcotion():void {
		outputText("\n\n<b>(Gained 1 diluted Arcane Regen Concotion!)</b>\n\n");
		inventory.takeItem(consumables.D_ARCON, curry(NonEquipmentMenu, 3));
	}
	public function AddArcaneRegenConcotion():void {
		outputText("\n\n<b>(Gained 1 Arcane Regen Concotion!)</b>\n\n");
		inventory.takeItem(consumables.AREGCON, curry(NonEquipmentMenu, 3));
	}
	public function AddSoulBlastManual():void {
		outputText("\n\n<b>(Gained 1 Soul Blast Manual!)</b>\n\n");
		inventory.takeItem(consumables.SOBLMAN, curry(NonEquipmentMenu, 1));
	}
	public function AddEIchor():void {
		outputText("\n\n<b>(Gained 1 E.Ichor!)</b>\n\n");
		inventory.takeItem(useables.E_ICHOR, curry(NonEquipmentMenu, 1));
	}
	public function AddLethicite1():void {
		outputText("\n\n<b>(Gained 1 (light coooked) Lethicite!)</b>\n\n");
		inventory.takeItem(consumables.LETH0TE, AddLethicite);
	}
	public function AddLethicite2():void {
		outputText("\n\n<b>(Gained 1 (medium coooked) Lethicite!)</b>\n\n");
		inventory.takeItem(consumables.LETH1TE, AddLethicite);
	}
	public function AddLethicite3():void {
		outputText("\n\n<b>(Gained 1 (heavy coooked) Lethicite!)</b>\n\n");
		inventory.takeItem(consumables.LETH2TE, AddLethicite);
	}
	public function AddLethicite4():void {
		outputText("\n\n<b>(Gained 1 (super heavy coooked) Lethicite!)</b>\n\n");
		inventory.takeItem(consumables.LETH3TE, AddLethicite);
	}
	public function AddDisplacerFruit():void {
		outputText("\n\n<b>(Gained 1 Displacer Fruit!)</b>\n\n");
		inventory.takeItem(consumables.D_FRUIT, curry(NonEquipmentMenu, 1));
	}
	public function AddAbyssalSharkTooth():void {
		outputText("\n\n<b>(Gained 1 Abyssal Shark Tooth!)</b>\n\n");
		inventory.takeItem(consumables.ASTOOTH, curry(NonEquipmentMenu, 1));
	}
	public function AddDarkFaeEarShapedPlant():void {
		outputText("\n\n<b>(Gained 1 Dark Fae ear shaped plant!)</b>\n\n");
		inventory.takeItem(consumables.DELFEARS, curry(NonEquipmentMenu, 1));
	}
	public function AddAlicornium():void {
		outputText("\n\n<b>(Gained 1 Alicornium!)</b>\n\n");
		inventory.takeItem(consumables.ALICORN, curry(NonEquipmentMenu, 1));
	}
	public function AddMethir():void {
		outputText("\n\n<b>(Gained 1 Methir crystal!)</b>\n\n");
		inventory.takeItem(consumables.METHIRC, curry(NonEquipmentMenu, 1));
	}
	public function AddCurrentDebugItem():void {
		outputText("\n\n<b>(Gained 1 Testing gun!)</b>\n\n");
		inventory.takeItem(weaponsrange.M1CERBE, curry(NonEquipmentMenu, 1));
	}
	public function AddSkybornSeed():void {
		outputText("\n\n<b>(Gained 1 Skyborn Seed!)</b>\n\n");
		inventory.takeItem(consumables.SKYSEED, curry(NonEquipmentMenu, 2));
	}
	public function AddBehemothCum():void {
		outputText("\n\n<b>(Gained 1 vial of Behemoth Cum!)</b>\n\n");
		inventory.takeItem(consumables.BHMTCUM, curry(NonEquipmentMenu, 2));
	}
	public function AddEbonbloom():void {
		outputText("\n\n<b>(Gained 1 Ebonbloom!)</b>\n\n");
		inventory.takeItem(useables.EBONBLO, curry(MaterialMenu, 1));
	}
	public function AddWorldTreeBranch():void {
		outputText("\n\n<b>(Gained 1 Wold Tree branch!)</b>\n\n");
		inventory.takeItem(useables.WT_BRAN, curry(MaterialMenu, 1));
	}
	public function EarlyAscension():void {
		if (flags[kFLAGS.LETHICE_DEFEATED] == 1) {
			outputText("\n\n<b>You've already used this cheat code!</b>");
		}
		else {
			flags[kFLAGS.LETHICE_DEFEATED] = 1;
			outputText("\n\n<b>You can Ascend now even if you not beaten Lethice yet!</b>");
		}
		doNext(StatsAscensionMenu2);
	}
	public function IncreaseAscensionCounter():void {
		outputText("\n\n<b>Your NG tier increased by 1!</b>");
		flags[kFLAGS.NEW_GAME_PLUS_LEVEL] += 1;
		doNext(StatsAscensionMenu2);
	}
	public function DecreaseAscensionCounter():void {
		outputText("\n\n<b>Your NG tier decreased by 1!</b>");
		flags[kFLAGS.NEW_GAME_PLUS_LEVEL] -= 1;
		doNext(StatsAscensionMenu2);
	}

	public function AddAscenionPerkPoints(incAmt:int):void{
		outputText("\n\n<b>You have gained " + incAmt + " Ascension perk points!</b>");
		player.ascensionPerkPoints += incAmt;
		doNext(StatsAscensionMenu2);
	}

	public function modStatFlags(flagName:String, changeAmt:int):void
	{
		switch(flagName)
		{
			case "timesTransformed":
					flags[kFLAGS.TIMES_TRANSFORMED] += changeAmt;
					break;
		}
		modFlagsMenu();
	}

	public function ModCoreStats(core:String, incAmt:int):void{
		switch(core){
			case "Str":
				player.strStat.core.value += incAmt;
				break;
			case "Tou":
				player.touStat.core.value += incAmt;
				break;
			case "Spe":
				player.speStat.core.value += incAmt;
				break;
			case "Int":
				player.intStat.core.value += incAmt;
				break;
			case "Wis":
				player.wisStat.core.value += incAmt;
				break;
			case "Lib":
				player.libStat.core.value += incAmt;
				break;
			case "Sen":
				dynStats("sen", incAmt);
				break;
			case "Cor":
				dynStats("cor", incAmt);
				break;
			case "Tone":
				player.tone += incAmt;
				break;
			case "Thickness":
				player.thickness += incAmt;
				break;
			case "Feminity":
				player.femininity += incAmt;
				break;
		}
		statScreenRefresh();
		StatsAscensionMenu();
	}

	public function perkPointsCheat(cAmt:int):void{
		clearOutput();
		player.perkPoints += cAmt;
		outputText("\n\n<b>You now have " + player.perkPoints + " perk points!</b>");
		doNext(PerksGemsEXP);
	}

	public function addGemsXP(type:String, cAmt:int):void{
		clearOutput();
		if (type == "Gems"){
			player.gems += cAmt;
			outputText("\n\n<b>You now have " + player.gems + " gems!</b>");
		}
		else if (type == "XP"){
			player.XP += cAmt;
			outputText("\n\n<b>You have gained " + cAmt + " XP!</b>");
		}
		doNext(PerksGemsEXP);
	}

	public function addsubLvl(type:String, cAmt:int):void{
		clearOutput();
		if (type == "Lvl"){
			CoC.instance.playerInfo.levelUpMultipleTimes(cAmt);
			outputText("\n\n<b>You now have " + player.level + " levels!</b>");
		}
		else if (type == "DLvl"){
			player.level -= cAmt;
			outputText("\n\n<b>You have lost " + cAmt + " levels and are now " + player.level + "!</b>");
		}
		doNext(LevelDeLevel);
	}

	public function Stage10to12SoulPerks():void {
		if (player.hasPerk(PerkLib.FleshBodyOverlordStage)) {
			player.removePerk(PerkLib.FleshBodyOverlordStage);
			outputText("\n\n<b>(Lost Perk: Flesh Body Overlord Stage!)</b>");
		}
		if (player.hasPerk(PerkLib.DaoistOverlordStage)) {
			player.removePerk(PerkLib.DaoistOverlordStage);
			outputText("\n\n<b>(Lost Perk: Daoist Overlord Stage!)</b>");
		}
		if (player.hasPerk(PerkLib.SoulKing)) {
			player.removePerk(PerkLib.SoulKing);
			outputText("\n\n<b>(Lost Perk: Soul King!)</b>");
		}
		if (player.hasPerk(PerkLib.SoulEmperor)) {
			player.removePerk(PerkLib.SoulEmperor);
			outputText("\n\n<b>(Lost Perk: Soul Emperor!)</b>");
		}
		if (player.hasPerk(PerkLib.SoulAncestor)) {
			player.removePerk(PerkLib.SoulAncestor);
			outputText("\n\n<b>(Lost Perk: Soul Ancestor!)</b>");
		}
		doNext(SoulforceCheats);
	}
	public function TribulationPerks():void {
		if (!player.hasPerk(PerkLib.EclassHeavenTribulationSurvivor)) {
			player.createPerk(PerkLib.EclassHeavenTribulationSurvivor, 0, 0, 0, 0);
			outputText("\n\n<b>(Gained Perk: E class Heaven Tribulation Survivor!)</b>");
		}
		doNext(SoulforceCheats);
	}
	public function AddWhiteBook():void {
		outputText("\n\n<b>(Gained 1 White Book!)</b>\n\n");
		inventory.takeItem(consumables.W__BOOK, curry(NonEquipmentMenu, 3));
	}
	public function AddBlackBook():void {
		outputText("\n\n<b>(Gained 1 Black Book!)</b>\n\n");
		inventory.takeItem(consumables.B__BOOK, curry(NonEquipmentMenu, 3));
	}
	public function AddGreyBook():void {
		outputText("\n\n<b>(Gained 1 Grey Book!)</b>\n\n");
		inventory.takeItem(consumables.G__BOOK, curry(NonEquipmentMenu, 3));
	}
	public function AddRedManuscript():void {
		outputText("\n\n<b>(Gained 1 Red Manuscript!)</b>\n\n");
		inventory.takeItem(consumables.RMANUSC, curry(NonEquipmentMenu, 3));
	}
	public function AddCrimsonJade():void {
		outputText("\n\n<b>(Gained 1 Crimson Jade!)</b>\n\n");
		inventory.takeItem(consumables.CRIMS_J, curry(NonEquipmentMenu, 3));
	}
	public function AddThePearls():void {
		outputText("\n\n<b>(Gained set of items to get all perks countering Elemental Conjuer perks negative effects on stat caps!)</b>\n\n");
		inventory.takeItem(consumables.E3PEARL, AddThePearls1);
	}
	public function AddThePearls1():void {
		outputText("\n\n");
		inventory.takeItem(consumables.E5PEARL, AddThePearls2);
	}
	public function AddThePearls2():void {
		outputText("\n\n");
		inventory.takeItem(consumables.E7PEARL, curry(NonEquipmentMenu, 3));
	}
	public function AddWood():void {
		outputText("\n\n<b>(Gained 100 Wood!)</b>");
		CampStatsAndResources.WoodResc += 100;
		statScreenRefresh();
		curry(MaterialMenu, 1);
	}
	public function AddNail():void {
		outputText("\n\n<b>(Gained 50 Nails!)</b>");
		CampStatsAndResources.NailsResc += 50;
		statScreenRefresh();
		curry(MaterialMenu, 1);
	}
	public function AddStone():void {
		outputText("\n\n<b>(Gained 100 Stones!)</b>");
		CampStatsAndResources.StonesResc += 100;
		statScreenRefresh();
		curry(MaterialMenu, 1);
	}
	public function fightMonster(monsterClass:Class, setupFunc:Function = null):void {
		clearOutput();
		var monster:Monster = new monsterClass();
		if (setupFunc != null) setupFunc(monster);
		outputText("Entering battle with " + monster.short + "! Enjoy ^^");
		startCombat(monster);
	}
	public function FightForPearl():void {
		clearOutput();
		outputText("Entering battle with Deep Sea Kraken Boss! Enjoy ^^");
		startCombat(new Kraken());
	}
	public function FightMarae():void {
		clearOutput();
		outputText("Entering battle with Marae Boss! Enjoy ^^");
		startCombat(new Marae());
	}
	public function FightPierce():void {
		clearOutput();
		outputText("Entering battle with Pierce! Enjoy ^^");
		startCombat(new Pierce());
	}
	public function FightIridesian():void {
		SceneLib.iridesianFollower.firstMeetingIridesian();
	}
	public function FightLilith():void {
		clearOutput();
		outputText("Entering battle with devilish cute goth girl! Enjoy ^^");
		startCombat(new Lilith());
	}
	public function FightCarrera():void {
		clearOutput();
		outputText("Entering battle with another succubus or maybe not your every succubus? Enjoy ^^");
		startCombat(new Carrera());
	}
	public function FightWaizAbi():void {
		clearOutput();
		outputText("So you cheating and skipping guardian angel gaze to beat poor Bimbo Monke? You're a Sexual Predator... <i>Start to dial local police number</i>");
		menu();
		addButton(1, "LvL18", FightWaizAbi18);
		addButton(2, "LvL24", FightWaizAbi24);
		addButton(3, "LvL30", FightWaizAbi30);
	}
	public function FightWaizAbi18():void {
		flags[kFLAGS.WAIZABI_LVL_UP] = 0;
		startCombat(new WaizAbi());
	}
	public function FightWaizAbi24():void {
		flags[kFLAGS.WAIZABI_LVL_UP] = 1;
		startCombat(new WaizAbi());
	}
	public function FightWaizAbi30():void {
		flags[kFLAGS.WAIZABI_LVL_UP] = 2;
		startCombat(new WaizAbi());
	}
	public function FightSandMother():void {
		clearOutput();
		outputText("Entering battle with Sand Mother! Enjoy ^^");
		startCombat(new SandMother(), true)
	}
	public function FightSonya():void {
		clearOutput();
		outputText("Entering battle with Sonya! Enjoy ^^");
		startCombat(new Sonya());
	}
	public function FightRyuBi():void {
		clearOutput();
		outputText("Entering battle with RyuBi! Enjoy ^^");
		startCombat(new RyuBiDragon());
	}
	public function FightRandomnMalikore():void {
		clearOutput();
		outputText("Entering battle with some malikore! Enjoy ^^");
		startCombat(new Malikore());
	}
	public function LvLUPAurora():void {
		outputText("\n\n<b>Aurora get stronger! (cheat stop working when she reach max possible lvl for now (atm it's lvl 73))</b>");
		if (flags[kFLAGS.AURORA_LVL] < 13) flags[kFLAGS.AURORA_LVL]++;
		enemiesMenu();
	}
	public function DELvLAurora():void {
		outputText("\n\n<b>Aurora get weaker! (cheat stop working when she reach lvl 1)</b>");
		if (flags[kFLAGS.AURORA_LVL] > 1) flags[kFLAGS.AURORA_LVL]--;
		enemiesMenu();
	}
	public function LvLUPEva():void {
		outputText("\n\n<b>Evangeline get stronger! (cheat stop working when she reach max possible lvl for now (atm it's lvl 42))</b>");
		if (flags[kFLAGS.EVANGELINE_LVL_UP] < 17) flags[kFLAGS.EVANGELINE_LVL_UP]++;
		enemiesMenu();
	}
	public function DELvLEva():void {
		outputText("\n\n<b>Evangeline get weaker! (cheat stop working when she reach lvl 12)</b>");
		if (flags[kFLAGS.EVANGELINE_LVL_UP] > 6) flags[kFLAGS.EVANGELINE_LVL_UP]--;
		enemiesMenu();
	}
	public function RevertCabinProgress():void {
		flags[kFLAGS.CAMP_CABIN_PROGRESS] = 2;
		doNext(SoulforceCheats);
	}
	public function GargoyleMenu():void {
		menu();
		addButton(0, "Human", BackToHumanForm).hint("Return to been fully human from gargoyle form test.");
		addButton(1, "Marble", MarbleGargoyleForm).hint("Turn into marble gargoyle form for tests.");
		addButton(2, "Alabaster", AlabasterGargoyleForm).hint("Turn into alabaster gargoyle form for tests.");
		addButton(14, "Back", SoulforceCheats);
	}
	public function BackToHumanForm():void {
		flags[kFLAGS.GARGOYLE_BODY_MATERIAL] = 0;
		player.skin.setBaseOnly({type:Skin.PLAIN});
		player.hairType = Hair.NORMAL;
		player.faceType = Face.HUMAN;
		player.tongue.type = Tongue.HUMAN;
		player.horns.type = Horns.NONE;
		player.beardLength = 0;
		player.beardStyle = 0;
		player.arms.type = Arms.HUMAN;
		player.tailType = Tail.NONE;
		player.tailRecharge = 0;
		player.wings.type = Wings.NONE;
		player.lowerBody = LowerBody.HUMAN;
		player.legCount = 2;
		player.eyes.type = Eyes.HUMAN;
		player.antennae.type = Antennae.NONE;
		player.ears.type = Ears.HUMAN;
		player.gills.type = Gills.NONE;
		player.rearBody.type = RearBody.NONE;
		player.skin.restore();
		if (player.hasPerk(PerkLib.GargoylePure)) player.removePerk(PerkLib.GargoylePure);
		if (player.hasPerk(PerkLib.GargoyleCorrupted)) player.removePerk(PerkLib.GargoyleCorrupted);
		player.removePerk(PerkLib.TransformationImmunity);
		clearOutput();
		outputText("You have become fully human again.");
		doNext(SoulforceCheats);
	}
	public function MarbleGargoyleForm():void {
		flags[kFLAGS.GARGOYLE_BODY_MATERIAL] = 1;
		player.skinColor                     = "light grey";
		player.hairColor                     = "light grey";
		clearOutput();
		outputText("You have become marble gargoyle. Now choose your wings shape.");
		doNext(WingShapeChoices);
	}
	public function AlabasterGargoyleForm():void {
		flags[kFLAGS.GARGOYLE_BODY_MATERIAL] = 2;
		player.skinColor                     = "quartz white";
		player.hairColor                     = "quartz white";
		clearOutput();
		outputText("You have become alabaster gargoyle. Now choose your wings shape.");
		doNext(WingShapeChoices);
	}
	public function WingShapeChoices():void {
		menu();
		addButton(0, "Bird", BirdWings);
		addButton(1, "Bat's", BatsWings);
	}
	public function BirdWings():void {
		flags[kFLAGS.GARGOYLE_WINGS_TYPE] = 1;
		clearOutput();
		outputText("Now choose your arms shape.");
		doNext(ArmTypeChoices);
	}
	public function BatsWings():void {
		flags[kFLAGS.GARGOYLE_WINGS_TYPE] = 2;
		clearOutput();
		outputText("Now choose your arms shape.");
		doNext(ArmTypeChoices);
	}
	public function ArmTypeChoices():void {
		menu();
		addButton(0, "Gargy", BirdArms);
		addButton(1, "Human", BatsWings);
	}
	public function BirdArms():void {
		player.arms.type = Arms.GARGOYLE;
		clearOutput();
		outputText("Now choose your tail shape.");
		doNext(TailTypeChoices);
	}
	public function BatsArms():void {
		player.arms.type = Arms.GARGOYLE_2;
		clearOutput();
		outputText("Now choose your tail shape.");
		doNext(TailTypeChoices);
	}
	public function TailTypeChoices():void {
		menu();
		addButton(0, "Whip-like", BirdTail);
		addButton(1, "Mace-like", BatsTail);
	}
	public function BirdTail():void {
		player.tailType = Tail.GARGOYLE;
		clearOutput();
		outputText("Now choose your legs shape.");
		doNext(LegsTypeChoices);
	}
	public function BatsTail():void {
		player.tailType = Tail.GARGOYLE_2;
		clearOutput();
		outputText("Now choose your legs shape.");
		doNext(LegsTypeChoices);
	}
	public function LegsTypeChoices():void {
		menu();
		addButton(0, "Gargy", BirdLegs);
		addButton(1, "Human", BatsLegs);
	}
	public function BirdLegs():void {
		player.lowerBody = LowerBody.GARGOYLE;
		clearOutput();
		outputText("Now choose your feeding style.");
		doNext(SustainTypeChoices);
	}
	public function BatsLegs():void {
		player.lowerBody = LowerBody.GARGOYLE_2;
		clearOutput();
		outputText("Now choose your feeding style.");
		doNext(SustainTypeChoices);
	}
	public function SustainTypeChoices():void {
		menu();
		addButton(0, "Soulforce", BirdSustain);
		addButton(1, "Milk & Cum", BatsSustain);
	}
	public function BirdSustain():void {
		player.createPerk(PerkLib.GargoylePure,0,0,0,0);
		player.createPerk(PerkLib.TransformationImmunity, 0, 0, 0, 0);
		clearOutput();
		outputText("Now your PC will became Prototype Gargoyle ^^");
		doNext(GargoyleBodyChanges);
	}
	public function BatsSustain():void {
		player.createPerk(PerkLib.GargoyleCorrupted,0,0,0,0);
		player.createPerk(PerkLib.TransformationImmunity,0,0,0,0);
		clearOutput();
		outputText("Now your PC will became Prototype Gargoyle ^^");
		doNext(GargoyleBodyChanges);
	}
	public function GargoyleBodyChanges():void {
		if (flags[kFLAGS.GARGOYLE_BODY_MATERIAL] == 1) {
			player.skinColor = "light grey";
			player.hairColor = "light grey";
		}
		if (flags[kFLAGS.GARGOYLE_BODY_MATERIAL] == 2) {
			player.skinColor = "quartz white";
			player.hairColor = "quartz white";
		}
		player.skin.setBaseOnly({type:Skin.STONE});
		player.hairType = Hair.NORMAL;
		player.faceType = Face.DEVIL_FANGS;
		player.tongue.type = Tongue.DEMONIC;
		player.horns.type = Horns.GARGOYLE;
		player.horns.count = 12 + rand(4);
		player.beardLength = 0;
		player.beardStyle = 0;
		player.tailRecharge = 0;
		player.wings.type = Wings.GARGOYLE_LIKE_LARGE;
		player.legCount = 2;
		player.eyes.type = Eyes.GEMSTONES;
		player.antennae.type = Antennae.NONE;
		player.tongue.type = Tongue.DEMONIC;
		player.ears.type = Ears.ELFIN;
		player.gills.type = Gills.NONE;
		player.rearBody.type = RearBody.NONE;
		if (player.hasStatusEffect(StatusEffects.BlackNipples)) player.removeStatusEffect(StatusEffects.BlackNipples);
		//	if (player.averageNipplesPerBreast() > 1) player.breastRows[x].nipplesPerBreast = 1;
		if (player.hasStatusEffect(StatusEffects.Feeder)) {
			player.removeStatusEffect(StatusEffects.Feeder);
			player.removePerk(PerkLib.Feeder);
		}
		doNext(SoulforceCheats);
	}
	public function lilytest():void {
		SceneLib.lily.lilyEncounter();
	}
	}
}
