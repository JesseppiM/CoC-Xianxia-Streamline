package classes.Items.Alchemy {
import classes.Items.Useable;
import classes.Scenes.SceneLib;

public class AlembicCatalyst extends Useable {
	public var reagentType:int;
	public var power:int;
	public var chanceFactor:Number;
	public function AlembicCatalyst(id:String, reagentType:int, power:int) {
		var shortName:String;
		var longName:String;
		var compName:String;
		switch (reagentType) {
			case AlchemyLib.RT_SUBSTANCE:
				shortName = "Sub.";
				longName  = "substantial";
				compName  = "substance";
				break;
			case AlchemyLib.RT_ESSENCE:
				shortName = "Ess."
				longName  = "essential";
				compName  = "essence";
				break;
			case AlchemyLib.RT_RESIDUE:
				shortName = "Res.";
				longName  = "residual";
				compName  = "residue";
				break;
			case AlchemyLib.RT_PIGMENT:
				shortName = "Pig.";
				longName  = "colorful";
				compName  = "pigment";
				break;
		}
		var value:Number;
		var powerName:String;
		var chanceFactor:Number;
		switch (power) {
			case 1:
				shortName = "Min." + shortName;
				longName  = "minor " + longName + " catalyst";
				powerName = "slightly increases";
				value        = 1000;
				chanceFactor = 1.5;
				break;
			case 2:
				shortName = "Cmn." + shortName;
				longName  = "common " + longName + " catalyst";
				powerName = "increases";
				value        = 5000;
				chanceFactor = 2;
				break;
			case 3:
			default:
				shortName = "Maj." + shortName;
				longName  = "major " + longName + " catalyst";
				powerName = "greatly increases";
				value        = 10000;
				chanceFactor = 3;
				break;
		}
		shortName +="ACat";
		var description:String = "This magical crystal belongs to an alchemist's catalyst set. Use it to add it to your Alembic Catalyst Set (key item), which lets your alembic favor substances or residues."
		super(id, shortName, longName, value, description);
		this.chanceFactor = chanceFactor;
		this.reagentType = reagentType;
		this.power       = power;
	}
	
	override public function useItem():Boolean {
		// Old catalysts are merged into the Alembic Catalyst Set key item
		outputText("You examine the magical crystal, then slot it into the matching gap of your alchemy kit.");
		outputText("\n\n");
		if (SceneLib.crafting.hasCatalystSet()) {
			outputText("<b>You already own the Alembic Catalyst Set, so this crystal just joins the spares.</b>");
		} else {
			SceneLib.crafting.giveCatalystSet();
			outputText("<b>You now have the Alembic Catalyst Set! (Key item)</b> Use the Catalyst button in the 'Crafting - Extract' menu to choose what it favors.");
		}
		return false;
	}
}
}
