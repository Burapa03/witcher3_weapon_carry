/*
function GetMagicBook() : W3SpellBook
{
	var book 			 : W3SpellBook;
	
	book = (W3SpellBook)theGame.GetEntityByTag( 'magicspellbook' );
	return book;
}


exec function settspell( n: name ) 
{
	GetMagicVigil().GetMagicBook().setspell( n );
}

exec function showspell() 
{
	GetMagicVigil().GetMagicBook().getspell();
}

exec function spellbook() 
{
	theGame.GetGuiManager().ShowNotification( GetMagicVigil().GetMagicBook() );
}


class W3SpellBook extends CPeristentEntity
{

	private saved var spelladded : bool;	
	private saved var spell : name;	

	public function setspell( value : name )
	{
		spell = value;
	
	}

	
	public function getspell()
	{
	
		theGame.GetGuiManager().ShowNotification( spell );
	}



}
*/