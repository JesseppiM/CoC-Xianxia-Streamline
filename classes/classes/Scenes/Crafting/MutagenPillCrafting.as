package classes.Scenes.Crafting {
import classes.GlobalFlags.kFLAGS;
import classes.ItemType;
import classes.Items.Alchemy.AlchemyLib;
import classes.Scenes.Crafting;
import classes.Scenes.SceneLib;
import classes.Transformations.PossibleEffect;
import classes.Transformations.Transformation;

public class MutagenPillCrafting extends AbstractPillCraftingContent {
	public function get furnaceLevel():int {
		return Crafting.furnaceLevel;
	}

	public function MutagenPillCrafting() {
	}

	// Runtime state variables - not saved, must be cleared when you leave the scene
	private var furnaceSubstance:int = AlchemyLib.AE_NONE;
	private var furnaceEssence:int   = AlchemyLib.AS_NONE;

	public override function craftingMenu():void {
		clearOutput();

		outputText("<b>Tool quality</b>: " + furnaceName());
		outputText("\n<b>Substance</b>: " + (furnaceSubstance ? AlchemyLib.Substances[furnaceSubstance].name : "<i>none</i>"));
		outputText("\n<b>Essence</b>: " + (furnaceEssence ? AlchemyLib.Essences[furnaceEssence].name : "<i>none</i>"));
		printStonesInFurnace();

		outputText("\n<b>Skill</b>: " + player.alchemySkillLevel);
		outputText("\n<b>Result</b>: ");
		if (debug || crafting.hasRecipeBook() || crafting.isTfPillKnown(furnaceSubstance, furnaceEssence)) {
			var tf:PossibleEffect = Transformation.findSETf(furnaceSubstance, furnaceEssence);
			if (tf) {
				outputText(tf.alchemyLongName);
			} else {
				outputText("<b>Impossible combination!</b>")
			}
		} else {
			outputText("???")
		}
		printRefinementChances();

		// [ Refine!] [Substanc] [Essence ] [        ] [        ]
		// [Add SS  ] [Take SS ] [        ] [        ] [        ]
		// [        ] [        ] [        ] [ Clean  ] [ Back   ]
		menu();
		button(0).show("Refine!", doRefinePill)
				 .hint("Refine the pill.")
				 .disableIf(furnaceSubstance == 0, "Select an alchemical substance.")
				 .disableIf(furnaceEssence == 0, "Select an alchemical essence.")
		button(1).show("Substance", curry(crafting.selectReagent, AlchemyLib.RT_SUBSTANCE, selectSubstance, craftingMenu, furnaceSubstance));
		button(2).show("Essence", curry(crafting.selectReagent, AlchemyLib.RT_ESSENCE, selectEssence, craftingMenu, furnaceEssence));
		button(3).show("Recipe Book", recipeBookMenu)
				 .hint("Preview which substance + essence pairs make a pill, using the reagents you have.")
				 .disableIf(!crafting.hasRecipeBook(), "You need the Alchemy Recipe Book. It comes with Tel'Adre Magazine Issue 2.");
		setAddSSButton(5);
		setTakeSSButton(6);
		button(13).show("Cancel", cleanTheFurnace)
				  .hint("Cancel refinement and take back the resources.")
				  .disableIf(furnaceSubstance == 0 && furnaceEssence == 0 && furnaceStones == 0);
		button(14).show("Back", crafting.craftingMain)
				  .icon("Back")
				  .disableIf(furnaceSubstance > 0 || furnaceEssence != 0 || furnaceStones != 0,
						  "Empty the furnace first!");
	}
	// Recipe Book: every valid pill you could make from your current stock.
	// Narrowed to the selected essence or substance when one is in the furnace.
	private function recipeBookMenu():void {
		clearOutput();
		outputText("<b>Alchemy Recipe Book</b>\n");
		var essences:Array   = crafting.listAlchemyReagents(AlchemyLib.RT_ESSENCE).sortOn("2");
		var substances:Array = crafting.listAlchemyReagents(AlchemyLib.RT_SUBSTANCE).sortOn("2");
		var essenceIds:Array   = [];
		var substanceIds:Array = [];
		var el:Array;
		if (furnaceEssence) essenceIds.push(furnaceEssence);
		else for each (el in essences) essenceIds.push(el[3]);
		if (furnaceSubstance) substanceIds.push(furnaceSubstance);
		else for each (el in substances) substanceIds.push(el[3]);
		if (furnaceEssence || furnaceSubstance) outputText("Showing recipes for what is in the furnace.\n");
		var found:int = 0;
		for each (var e:int in essenceIds) {
			var lines:Array = [];
			for each (var s:int in substanceIds) {
				var tf:PossibleEffect = Transformation.findSETf(s, e);
				if (!tf) continue;
				lines.push("<li>+ " + AlchemyLib.Substances[s].name + " substance: " + tf.alchemyLongName + "</li>");
			}
			if (lines.length == 0) continue;
			found += lines.length;
			outputText("\n<b>" + AlchemyLib.Essences[e].name + " essence</b><ul>" + lines.join("") + "</ul>");
		}
		if (found == 0) outputText("\nNo valid pills can be made from the reagents you have" + (furnaceEssence || furnaceSubstance ? " with this selection" : "") + ".");
		menu();
		button(14).show("Back", craftingMenu).icon("Back");
	}
	private function selectSubstance(i:int):void {
		if (furnaceSubstance) crafting.addSubstance(furnaceSubstance);
		furnaceSubstance = i;
		craftingMenu();
	}
	private function selectEssence(i:int):void {
		if (furnaceEssence) crafting.addEssence(furnaceEssence);
		furnaceEssence = i;
		craftingMenu();
	}
	private function doRefinePill():void {
		clearOutput();

		outputText("The soulforce-powered furnace roars and dissolves the ingredients into tiny particles. They circle in complicated orbits, intertwine and recombine in seemingly chaotic ways until forming a turbulent cloud. ");
		if (furnaceStones > 0) {
			outputText("The " + (furnaceStones > 1 ? "spirit stones" : "spirit stone") + " crumble and release the soulforce, fueling the process and empowering the mixture. ");
		}
		var chances:/*Number*/Array = calcPillChances();
		var pillPower:int;
		if (crafting.isLuckyXianxiaMC()) {
			crafting.useXianxiaMCLuck();
			pillPower = AlchemyLib.PP_RADIANT;
		} else {
			pillPower = weightedRandom([
				[chances[0], 0],
				[chances[1], 1],
				[chances[2], 2],
				[chances[3], 3],
				[chances[4], 4],
				[chances[5], 5]
			]);
		}
		outputText("[pg]");
		if (pillPower == 0) {
			outputText("The cloud slows down then suddenly <b>collapses in violent implosion</b>, covering the area in smoke and soot. Unfortunately, the refining had failed.");
			outputText("\n\nCleaning this mess would take some time...");
			furnaceSubstance = 0;
			furnaceEssence   = 0;
			furnaceStones    = 0;
			player.giveAlchemyXP(AlchemyLib.PillPowerTiers[0].xp);
			doNext(camp.returnToCampUseOneHour);
		} else {
			crafting.setTfPillKnown(furnaceSubstance, furnaceEssence);
			var npills:int = pillCount();
			outputText("The whirling cloud slows down, then shrinks into " +
					numberOfThings(npills, "cherry-sized orb", "cherry-sized orbs") +
					" at the bottom of the furnace.\n\n");
			if (Transformation.findSETf(furnaceSubstance, furnaceEssence)) {
				var pill:ItemType = itemTemplates.createMutagenPill(furnaceSubstance, furnaceEssence, pillPower);
				furnaceSubstance  = 0;
				furnaceEssence    = 0;
				furnaceStones     = 0;
				outputText("<b>You've successfully refined " + (npills > 1 ? npills + " x " : "a ") + pill.longNameBase + "!</b>");
				player.giveAlchemyXP(AlchemyLib.PillPowerTiers[pillPower].xp);
				givePills(pill, npills, craftingMenu);
			} else {
				outputText("However, " + (npills > 1 ? "they crumble" : "it crumbles") + " into gray dust due to incompatibility. <b>It seems that you can't refine " +
						AlchemyLib.Essences[furnaceEssence].name +
						" essence with " +
						AlchemyLib.Substances[furnaceSubstance].name + " substance!</b>");
				furnaceSubstance = 0;
				furnaceEssence   = 0;
				furnaceStones    = 0;
				player.giveAlchemyXP(AlchemyLib.PillPowerTiers[0].xp);
				doNext(craftingMenu);
			}
		}
	}
	protected override function cleanTheFurnace():void {
		if (furnaceSubstance != 0) {
			outputText("\nYou carefully collect the " + AlchemyLib.Substances[furnaceSubstance].name + " substance and put it back in into your alchemical storage.");
			crafting.addSubstance(furnaceSubstance);
			furnaceSubstance = 0;
		}
		if (furnaceEssence != 0) {
			outputText("\nYou carefully collect the " + AlchemyLib.Essences[furnaceEssence].name + " essence and put it back in into your alchemical storage.");
			crafting.addEssence(furnaceEssence);
			furnaceEssence = 0;
		}
		super.cleanTheFurnace();
	}

}
}
