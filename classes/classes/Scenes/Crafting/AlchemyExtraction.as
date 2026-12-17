package classes.Scenes.Crafting {
import classes.BaseContent;
import classes.ItemSlotClass;
import classes.Items.Alchemy.AlchemyLib;
import classes.Items.Alchemy.AlchemyReagent;
import classes.Items.Alchemy.AlembicCatalyst;
import classes.Items.Consumable;
import classes.Scenes.Crafting;
import classes.Scenes.SceneLib;
import classes.internals.EnumValue;

import coc.view.CoCButton;

import flash.utils.Dictionary;

public class AlchemyExtraction extends BaseContent {
	
	public function AlchemyExtraction() {
	}
	private function get alembicLevel():int {
		return Crafting.alembicLevel;
	}
	
	
	public function alembicName():String {
		return alembicObject().name;
	}
	public function alembicObject():EnumValue {
		return Crafting.ALEMBIC_LEVELS[alembicLevel];
	}
	
	private var alembicItem:Consumable = null;
	private var alembicItemCount:int   = 0;
	public function alembicCapacity():int {
		return 10;
	}
	// Reward multiplier from the alembic tier: simple x1, good x2, ancient x5
	public function alembicMultiplier():int {
		return Crafting.tierMultiplier(alembicLevel);
	}
	// Number of substance/residue rolls per ingredient: 2, +1 for every 2 alchemy skill levels
	public function alembicRolls():int {
		return 2 + Math.floor(0.5 * player.alchemySkillLevel);
	}
	private function get catalystFocus():int {
		return Crafting.catalystFocus;
	}
	// Roll weights: [unused, substance, essence, residue, pigment].
	// Essences and pigments are guaranteed, so rolls only pick substances and residues.
	private function calcChances():/*Number*/Array {
		var result:/*Number*/Array = [0, 0, 0, 0, 0];
		if (!alembicItem) return result;
		if (alembicItem.substances) result[AlchemyLib.RT_SUBSTANCE] = 1;
		if (alembicItem.residues) result[AlchemyLib.RT_RESIDUE] = 1;
		if (SceneLib.crafting.hasCatalystSet() && result[catalystFocus] > 0) {
			result[catalystFocus] *= 1.5;
		}
		if (result[AlchemyLib.RT_SUBSTANCE] + result[AlchemyLib.RT_RESIDUE] <= 0) return result;
		return normalizeArray(result, 100);
	}
	private function hasRolls():Boolean {
		return Boolean(alembicItem && (alembicItem.substances || alembicItem.residues));
	}
	// One of each essence and pigment the ingredient can produce (duplicates removed)
	private function guaranteedReagents():/*AlchemyReagent*/Array {
		var result:Array = [];
		if (!alembicItem) return result;
		for each (var ar:AlchemyReagent in concat(alembicItem.getRefineReagents(AlchemyLib.RT_ESSENCE), alembicItem.getRefineReagents(AlchemyLib.RT_PIGMENT))) {
			if (result.indexOf(ar) < 0) result.push(ar);
		}
		return result;
	}
	private function focusName():String {
		switch (catalystFocus) {
			case AlchemyLib.RT_SUBSTANCE: return "substances";
			case AlchemyLib.RT_RESIDUE: return "residues";
		}
		return "none";
	}
	private function cycleFocus():void {
		switch (catalystFocus) {
			case AlchemyLib.RT_NOTHING: Crafting.catalystFocus = AlchemyLib.RT_SUBSTANCE; break;
			case AlchemyLib.RT_SUBSTANCE: Crafting.catalystFocus = AlchemyLib.RT_RESIDUE; break;
			default: Crafting.catalystFocus = AlchemyLib.RT_NOTHING;
		}
		extractionMenu();
	}
	private function reagentLabel(ar:AlchemyReagent):String {
		if (debug || SceneLib.crafting.hasRecipeBook() || SceneLib.crafting.isReagentKnown(alembicItem.id, ar.type, ar.key())) {
			return ar.name();
		}
		return "???";
	}
	
	private var inventoryPage:int = 0;
	private var usePearl:Boolean  = false;
	private function goBack():void {
		inventoryPage = 0;
		usePearl      = false;
		SceneLib.crafting.craftingMain();
	}
	private function extractionMenuPage(inventoryPage:int, usePearl:Boolean):void {
		this.inventoryPage = inventoryPage;
		this.usePearl      = usePearl;
		extractionMenu();
	}
	public function extractionMenu():void {
		clearOutput();
		SceneLib.crafting.syncAlchemyKeyItems();
		var book:Boolean = SceneLib.crafting.hasRecipeBook();
		var mult:int = alembicMultiplier();
		if (alembicItemCount > 0) {
			outputText("You have " + alembicItemCount + " x " + alembicItem.longNameBase + " in your " + alembicName() + ". ");
		} else {
			outputText("Your " + alembicName() + " is empty. ")
		}
		outputText("\n\n");
		
		var chances:/*Number*/Array = calcChances();
		outputText("<b>Tool quality</b>: " + alembicName() + " (rewards x" + mult + ")");
		outputText("\n<b>Catalyst set</b>: " + (SceneLib.crafting.hasCatalystSet() ? "focus on " + focusName() : "<i>none</i>"));
		outputText("\n<b>Ingredient</b>: " + (alembicItem ? alembicItemCount + " x " + alembicItem.longNameBase : "<i>none</i>"));
		outputText("\n<b>Skill</b>: " + player.alchemySkillLevel);
		outputText("\n<b>Substance/residue rolls</b>: " + alembicRolls() + " per ingredient");
		if (alembicItem) {
			var n:int = alembicItemCount * mult;
			var ar:AlchemyReagent;
			outputText("\n<b>Guaranteed output</b>:<ul>");
			var any:Boolean = false;
			for each (ar in guaranteedReagents()) {
				outputText("<li>" + n + " x " + reagentLabel(ar) + "</li>");
				any = true;
			}
			if (!any) outputText("<li><i>none</i></li>");
			outputText("</ul>");
			if (hasRolls()) {
				var rolls:int = alembicRolls() * alembicItemCount;
				outputText("<b>Rolled output</b>: " + (rolls * mult) + " reagents in total");
				outputText("<ul>");
				if (chances[AlchemyLib.RT_SUBSTANCE] > 0) outputText("<li>Substance: " + floor(chances[AlchemyLib.RT_SUBSTANCE]) + "% per roll</li>");
				if (chances[AlchemyLib.RT_RESIDUE] > 0) outputText("<li>Residue: " + floor(chances[AlchemyLib.RT_RESIDUE]) + "% per roll</li>");
				outputText("</ul>");
				if (book) {
					outputText("<b>Recipe Book - possible rolled results</b>:<ul>");
					printRollTable(alembicItem.residues, AlchemyLib.RT_RESIDUE, chances[AlchemyLib.RT_RESIDUE]);
					printRollTable(alembicItem.substances, AlchemyLib.RT_SUBSTANCE, chances[AlchemyLib.RT_SUBSTANCE]);
					outputText("</ul>");
				} else {
					outputText("<b>Possible rolled results</b>:<ul>");
					for each (ar in concat(alembicItem.getRefineReagents(AlchemyLib.RT_RESIDUE), alembicItem.getRefineReagents(AlchemyLib.RT_SUBSTANCE))) {
						outputText("<li>" + reagentLabel(ar) + "</li>");
					}
					outputText("</ul>");
				}
			}
		}
		outputText("\n\n");
		
		// [Extract!] [Catalyst] [TakeItem] [        ] [        ]
		// [ item1  ] [ item2  ] [ item3  ] [ item4  ] [ item5  ]
		// [ < prev ] [Inv/Pear] [ next > ] [        ] [ Back   ]
		menu();
		
		button(0).show("Extract!", doExtract)
				 .hint("Perform the extraction. " +
						 "The ingredient" + (alembicItemCount > 1 ? "s" : "") + " will be destroyed.")
				 .disableIf(alembicItem == null, "You need to put an ingredient into the alembic!");
		button(1).show("Catalyst", cycleFocus)
				 .hint("Change which rolled reagent your Alembic Catalyst Set favors (x1.5 chance).\n\nCurrent focus: " + focusName() + ".")
				 .disableIf(!SceneLib.crafting.hasCatalystSet(), "You need an Alembic Catalyst Set. Buy one at the He'Xin'Dao alchemy stall.");
		button(2).show("Take Ingred.", takeIngredient)
				 .hint("Put " + (alembicItem ? alembicItem.longName : "the ingredient") + " back into inventory.\n\nHold Shift to take all.")
				 .disableIf(alembicItem == null);
		
		var storage:/*ItemSlotClass*/Array;
		if (usePearl) {
			storage = inventory.pearlStorageSlice();
		} else {
			storage = player.itemSlots.slice(0, player.itemSlotCount());
		}
		var i:int;
		var offset:int = inventoryPage * 5;
		for (i = 0; i < 5; i++) {
			var slot:ItemSlotClass = storage[offset + i];
			if (!slot) continue;
			var isIngredient:Boolean = (slot.itype is Consumable) && (slot.itype as Consumable).isRefinable;
			var btn:CoCButton        = button(5 + i)
					.showForItemSlot(slot, curry(putItem, slot));
			if (slot.itype is AlembicCatalyst) {
				btn.hint("Add this old catalyst to your Alembic Catalyst Set.");
			} else if (isIngredient) {
				if (alembicItem != null && alembicItem != slot.itype) {
					btn.disable("You cannot mix ingredients!");
				} else if (alembicItemCount >= alembicCapacity()) {
					btn.disable("You cannot refine more ingredients at once!");
				}
			} else {
				btn.disable("This item cannot be refined.");
			}
		}
		button(10).show("Prev", curry(extractionMenuPage, inventoryPage - 1, usePearl))
				  .icon("Left")
				  .disableIf(inventoryPage == 0);
		if (inventory.pearlStorageSize() > 0) {
			button(11).show("Inv/Pearl", curry(extractionMenuPage, 0, !usePearl));
		}
		
		button(12).show("Next", curry(extractionMenuPage, inventoryPage + 1, usePearl))
				  .icon("Right")
				  .disableIf(inventoryPage >= Math.ceil(storage.length / 5) - 1);
		
		button(14).show("Back", goBack)
				  .icon("Back")
				  .disableIf(alembicItem != null, "Empty the alembic first!")
	}
	// Recipe Book: chance per roll of each reagent in a drop table
	private function printRollTable(table:Array, type:int, typeChance:Number):void {
		if (!table || typeChance <= 0) return;
		var sum:Number = 0;
		var pair:Array;
		for each (pair in table) sum += pair[0];
		if (sum <= 0) return;
		for each (pair in table) {
			var ar:AlchemyReagent = AlchemyReagent.getReagent(type, pair[1]);
			var pct:Number = typeChance * pair[0] / sum;
			outputText("<li>" + ar.name() + ": " + (pct >= 1 ? Math.round(pct) : Math.round(pct * 10) / 10) + "% per roll</li>");
		}
	}
	private function addResult(results:Dictionary, ac:AlchemyReagent, amount:int):void {
		if (ac in results) results[ac] += amount;
		else results[ac] = amount;
	}
	private function doExtract():void {
		clearOutput();
		outputText("You dissolve the " + alembicItem.longNameBase + " in the mixture and start the fire. You calmly watch the fumes raise and condense...\n\n");
		
		var chances:/*Number*/Array = calcChances();
		var mult:int = alembicMultiplier();
		// AlchemicReagent -> quantity
		var results:Dictionary = new Dictionary();
		var extracted:int      = 0;
		var ac:AlchemyReagent;
		var i:int;
		
		// Guaranteed: one of every essence and every pigment per ingredient
		for each (ac in guaranteedReagents()) {
			addResult(results, ac, alembicItemCount);
			extracted += alembicItemCount;
		}
		// Rolls: substances and residues
		if (hasRolls()) {
			var rolls:int = alembicRolls() * alembicItemCount;
			for (i = 0; i < rolls; i++) {
				ac = alembicItem.refine(chances);
				if (!ac) continue;
				addResult(results, ac, 1);
				extracted++;
			}
		}
		
		if (extracted == 0) {
			outputText("Strangely, nothing useful condenses from the " + alembicItem.longNameBase + ".");
		} else {
			player.giveAlchemyXP(extracted); // 1 alchemy XP per extracted reagent, before the tier multiplier
			outputText("The refining process was a <b>complete success</b>!\n");
			outputText("You've refined " + alembicItemCount + " x " + alembicItem.longNameBase + " into");
			if (mult > 1) outputText(" (x" + mult + " from your " + alembicName() + ")");
			var list:Array = objectEntries(results);
			outputText(":<ul>");
			for (i = 0; i < list.length; i++) {
				ac = list[i][0];
				var qty:int = list[i][1] * mult;
				SceneLib.crafting.setReagentKnown(alembicItem.id, ac.type, ac.key());
				outputText("<li>" + numberOfThings(qty, ac.name()));
				var n:int = SceneLib.crafting.addAlchemyReagent(ac, qty);
				if (n >= SceneLib.crafting.maxReagentCount()) outputText(" (MAX)");
				outputText("</li>");
			}
			outputText("</ul>");
		}
		
		// TODO @aimozg passage of time?
		alembicItem      = null;
		alembicItemCount = 0;
		doNext(extractionMenu);
	}
	private function putItem(slot:ItemSlotClass):void {
		if (slot.itype is AlembicCatalyst) {
			slot.removeOneItem();
			SceneLib.crafting.giveCatalystSet();
			clearOutput();
			outputText("You add the crystal to your <b>Alembic Catalyst Set</b>. (Key item)");
			doNext(extractionMenu);
			return;
		} else if (slot.itype is Consumable) {
			alembicItem = slot.itype as Consumable;
			var n:int   = shiftKeyDown ? Math.min(slot.quantity, alembicCapacity() - alembicItemCount) : 1;
			slot.removeMany(n);
			alembicItemCount += n;
		}
		extractionMenu();
	}
	private function takeIngredient():void {
		var n:int           = shiftKeyDown ? alembicItemCount : 1;
		var menuFn:Function = extractionMenu;
		while (n-- > 0 && alembicItemCount > 0) {
			alembicItemCount--;
			if (inventory.tryAddItemToPlayer(alembicItem) == 0) {
				inventory.takeItem(alembicItem, menuFn);
				menuFn = null;
				break;
			}
		}
		if (alembicItemCount == 0) alembicItem = null;
		if (menuFn != null) menuFn();
	}
	
}
}
