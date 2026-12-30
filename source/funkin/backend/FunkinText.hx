package funkin.backend;

import flixel.text.FlxText;
import flixel.util.FlxColor;
import openfl.Vector;
import openfl.display.BitmapData;
import openfl.geom.Point;

class FunkinText extends FlxText
{
	var _pad:Int;

	override function regenGraphic():Void{
		if (textField == null || !_regen)
			return;

		var pad:Int = 4;
		if (borderStyle != NONE)
		{
			var reach:Float = 1;
			if (borderStyle == SHADOW && shadowOffset != null)
				reach = Math.max(Math.abs(shadowOffset.x), Math.abs(shadowOffset.y));
			pad += Math.ceil(borderSize * reach);
		}

		var textW:Int = Math.ceil(textField.width);
		var textH:Int = Math.ceil(_autoHeight ? textField.textHeight : textField.height) + (_autoHeight ? 4 : 0);
		if (textField.textHeight == 0)
			textH = graphic != null ? graphic.height - _pad * 2 : 4;

		var fullW = textW + pad * 2;
		var fullH = textH + pad * 2;

		if (graphic == null || graphic.width != fullW || graphic.height != fullH || _pad != pad){
			_pad = pad;
			makeGraphic(fullW, fullH, FlxColor.TRANSPARENT, false, flixel.FlxG.bitmap.getUniqueKey("betterText"));
			
			if (_autoHeight) textField.height = textH;
			width = textW;
			height = textH;
			origin.set(fullW * 0.5, fullH * 0.5);
			_flashRect.setTo(0, 0, fullW, fullH);
		}
		else graphic.bitmap.fillRect(_flashRect, FlxColor.TRANSPARENT);

		if (textField.text != null && textField.text.length > 0) render(fullW, fullH);

		_regen = false;
		resetFrame();
	}

	function render(w:Int, h:Int):Void{
		var oldHeight = textField.height;
		if (!autoSize) textField.height = oldHeight + _pad;

		copyTextFormat(_defaultFormat, _formatAdjusted);
		_matrix.identity();
		_matrix.translate(_pad, _pad);

		if (borderStyle != NONE){
			applyFormats(_formatAdjusted, true);
			var mask = new BitmapData(w, h, true, 0);
			drawTextFieldTo(mask);

			if (borderStyle == SHADOW) drawShadow(mask);
			else drawOutline(mask, w, h);

			mask.dispose();
		}

		applyFormats(_formatAdjusted, false);
		var fill = new BitmapData(w, h, true, 0);
		drawTextFieldTo(fill);
		graphic.bitmap.copyPixels(fill, fill.rect, new Point(), null, null, true);
		fill.dispose();

		if (!autoSize) textField.height = oldHeight;
	}

	function drawShadow(mask:BitmapData):Void{
		var alpha = borderColor.alphaFloat;
		if (alpha < 1)
			mask.colorTransform(mask.rect, new openfl.geom.ColorTransform(1, 1, 1, alpha));

		var sx = shadowOffset == null ? 1.0 : shadowOffset.x;
		var sy = shadowOffset == null ? 1.0 : shadowOffset.y;
		var steps:Int = Std.int(Math.max(1, Math.ceil(borderSize)));
		if (alpha < 1) steps = 1;

		for (i in 0...steps){
			var d = borderSize * (steps - i) / steps;
			graphic.bitmap.copyPixels(mask, mask.rect, new Point(Math.round(sx * d), Math.round(sy * d)), null, null, true);
		}
	}

	function drawOutline(mask:BitmapData, w:Int, h:Int):Void{
		var src:Vector<UInt> = mask.getVector(mask.rect);
		var cover:Array<Float> = [for (i in 0...w * h) 0.0];
		var rgb:Array<Int> = [for (i in 0...w * h) 0];

		var r:Float = borderSize;
		var reach:Int = Math.ceil(r + 1);
		var brushX:Array<Int> = [];
		var brushY:Array<Int> = [];
		var brushD:Array<Float> = [];
		for (dy in -reach...reach + 1)
			for (dx in -reach...reach + 1){
				var d = Math.sqrt(dx * dx + dy * dy);
				if (d < r + 1){
					brushX.push(dx);
					brushY.push(dy);
					brushD.push(d);
				}
			}

		inline function alphaAt(i:Int):Int
			return (src[i] >>> 24) & 0xFF;

		for (y in 0...h)
			for (x in 0...w){
				var i = y * w + x;
				var a = alphaAt(i);
				if (a == 0)
					continue;

				if (x > 0 && y > 0 && x < w - 1 && y < h - 1 && alphaAt(i - 1) == 255 && alphaAt(i + 1) == 255
					&& alphaAt(i - w) == 255 && alphaAt(i + w) == 255){
					cover[i] = 1;
					rgb[i] = src[i] & 0xFFFFFF;
					continue;
				}

				var af:Float = a / 255;
				var col:Int = src[i] & 0xFFFFFF;
				for (k in 0...brushD.length){
					var nx = x + brushX[k];
					var ny = y + brushY[k];
					if (nx < 0 || ny < 0 || nx >= w || ny >= h) continue;

					var v = r - brushD[k] + af;
					if (v > 1) v = 1;

					var j = ny * w + nx;
					if (v > cover[j]){
						cover[j] = v;
						rgb[j] = col;
					}
				}
			}

		var alpha:Float = borderColor.alphaFloat;
		for (i in 0...w * h){
			var a:Int = Std.int(cover[i] * alpha * 255);
			src[i] = (a << 24) | rgb[i];
		}
		graphic.bitmap.setVector(graphic.bitmap.rect, src);
	}

	override public function draw():Void{
		regenGraphic();
		var p = _pad;
		offset.x += p;
		offset.y += p;
		super.draw();
		offset.x -= p;
		offset.y -= p;
	}

	override function updateHitbox():Void{
		super.updateHitbox();
		var textW = frameWidth - _pad * 2;
		var textH = frameHeight - _pad * 2;
		width = Math.abs(scale.x) * textW;
		height = Math.abs(scale.y) * textH;
		offset.set(-0.5 * (width - textW), -0.5 * (height - textH));
	}
}
