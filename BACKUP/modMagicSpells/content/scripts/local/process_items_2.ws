function process_items__tooltip( out text : string, optional scrolling : bool )		// NEXTGEN
{
	var txt_tmp							: string;
	var tier1								: bool;
	var item_name_quick 					: name;
	var item_name_trophy 					: name;

	text += Spells_checkAdditionalControls();

	item_name_quick = GetMagicVigil().magic_item_quickslot_name;
	
	if ( !scrolling )		// NEXTGEN
	{
		if ( get_magic_item_quickslot() != 'empty' )
		{
			item_name_quick = get_magic_item_quickslot();
		}
	}
	
	if ( item_name_quick != 'empty' && ( GetWitcherPlayer().IsItemEquippedByName( item_name_quick ) || scrolling ) && item_name_quick != 'None' ) 			// NEXTGEN
	{
		if ( item_name_quick == 'safe_tome' ) 
		{ 
			
			GetCustomSpellList( false, txt_tmp ); 
			
			text += txt_tmp;
			
			tier1 = false; 
			
		}
		else 
		{
			tier1 = true;
			text +="<font face=\"$BoldFont\">" + GetLocStringByKeyExt( "spells_cast_spell" ) +":" + "</font>";
		}
	}
	
	if ( tier1 )
	{
		text += checkQuickSlotSpells( item_name_quick );
	}
	
	item_name_trophy = get_magic_item_trophy();
	
	if ( item_name_quick != 'safe_tome' )
	{
		if ( item_name_trophy != 'empty' && item_name_trophy != 'spelltome_doll' ) 
		{
			if ( tier1 )
			{
				text +="<br/>";
				text +="<font face=\"$BoldFont\">" + GetLocStringByKeyExt( "spells_cast_spell_hold" ) +":" + "</font>";
			}
			else
			{
				text +="<font face=\"$BoldFont\">" + GetLocStringByKeyExt( "spells_cast_spell_hold" ) +":" + "</font>";
			}
		}
		
		text += Spells_checkTrophySpells( item_name_trophy );
	}
	
	text += Spells_checkManualAiming( tier1, item_name_quick, scrolling );	// NEXTGEN
}