package foxlite.objects.char;

import foxlite.funkin.FoxFunkinSprite;
import flixel.graphics.tile.FlxGraphicsShader;

class Character2D extends FoxFunkinSprite
{
    public var _source:Character;

    override public function new(x:Float, y:Float, z:Float, character:Character){
        super(character);

        _source = character;
        if (_source.isAtlasSprite){
            _source.useRenderTexture = true;
            _source.shader = new FlxGraphicsShader();
        }
    }
}