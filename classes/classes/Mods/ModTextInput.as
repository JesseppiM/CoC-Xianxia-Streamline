/**
 * MOD: added by the cheat-menu revamp (not part of upstream CoCX).
 * Small reusable helper to ask the player to type something (a number or a word)
 * using the same text box the game uses for the character name in character creation.
 */
package classes.Mods
{
	import classes.CoC;
	import classes.EngineCore;

	public class ModTextInput
	{
		/**
		 * Show a prompt with a text box, plus OK and Cancel buttons.
		 * @param prompt   text shown above the box
		 * @param onOk     called as onOk(typedText:String) when OK is clicked (the box is already hidden)
		 * @param onCancel called with no arguments when Cancel is clicked
		 * @param startText text pre-filled in the box
		 * @param maxChars longest allowed entry
		 */
		public static function show(prompt:String, onOk:Function, onCancel:Function, startText:String = "", maxChars:int = 30):void
		{
			EngineCore.clearOutput();
			EngineCore.outputText(prompt);
			EngineCore.outputText("\n\nType in the box below, then click OK.\n");
			var box:* = CoC.instance.mainView.nameBox;
			box.restrict = null;
			box.maxChars = maxChars;
			box.width = 165;
			box.text = startText;
			EngineCore.menu(); // also pushes the text above to the screen, so the box can be placed under it
			EngineCore.addButton(0, "OK", function ():void {
				var typed:String = box.text;
				hide();
				onOk(typed);
			});
			EngineCore.addButton(4, "Cancel", function ():void {
				hide();
				onCancel();
			});
			var mainText:* = CoC.instance.mainView.mainText;
			box.x = mainText.x + 5;
			box.y = mainText.y + 3 + mainText.textHeight;
			box.visible = true;
			if (box.stage) box.stage.focus = box;
		}

		/** Hide the text box and restore the settings character creation expects. */
		public static function hide():void
		{
			var box:* = CoC.instance.mainView.nameBox;
			box.visible = false;
			box.maxChars = 16;
			box.restrict = null;
		}

		/**
		 * Turn typed text into a whole number. Spaces and commas are ignored ("5,000" works).
		 * Returns NaN when the text is empty or is not a plain whole number.
		 */
		public static function parseWholeNumber(text:String):Number
		{
			if (text == null) return NaN;
			var cleaned:String = text.replace(/[\s,]/g, "");
			if (!/^-?\d{1,12}$/.test(cleaned)) return NaN;
			return Number(cleaned);
		}
	}
}
