function collect_spell_info( slot : string, out text : string, optional scrolling : bool ) : bool	// NEXTGEN
{
	var spell_name, spell_name2 : name; var signskill:ESkill; var alternate:bool; var act_signtype:ESignType; var alt:int; var state_n:name;
	
	var ret_text	: string;
	var tier1												: bool;
	var item_name_quick 									: name;
	var result, show_quick, show_trophy					: bool;

	result = false;

	item_name_quick = GetMagicVigil().magic_item_quickslot_name;
	
	if ( !scrolling )						// NEXTGEN
	{
		if ( get_magic_item_quickslot() != 'empty' )
		{
			item_name_quick = get_magic_item_quickslot();
		}
	}
	
	if ( item_name_quick != 'empty' && ( GetWitcherPlayer().IsItemEquippedByName( item_name_quick ) || scrolling ) && item_name_quick != 'None' ) 		// NEXTGEN
	{
		tier1 = true;
	}
	
	if ( slot == "QuickSlot" )
	{
		text += collect_spell_info_manualAiming( tier1, result, scrolling );		// NEXTGEN
	}
	else
	{
		text += collect_spell_info_addCombat		( slot );
		text += collect_spell_info_ardat			( slot );
		text += collect_spell_info_archonChain		( slot );
		text += collect_spell_info_spiritualBlade	( slot );
		
		if ( Spells_get_spell_info( item_name_quick, spell_name, signskill, alternate, act_signtype, alt, state_n, slot, true ) && tier1 )
		{
			text += "<font face=\"$BoldFont\">" + GetLocStringByKeyExt( "spells_cast_spell" ) +":" + "</font>";
			text += "<br/>";
			
			Spells_getBunchOfSpellsText( spell_name, ret_text );
			
			if ( ret_text != "" )
			{
				text += ret_text; 
				show_quick = true;
			}
			
			ret_text = "";
		}
		if ( Spells_get_spell_info_trophy( get_magic_item_trophy(), spell_name2, signskill, alternate, act_signtype, alt, state_n, slot, true ) )
		{
			show_trophy = true;
			if ( show_quick )
			{
				text += "<br/><br/>";
			}
			text += "<font face=\"$BoldFont\">" + GetLocStringByKeyExt( "spells_cast_spell_hold" ) +":" + "</font>";
			text += "<br/>";
			
			Spells_getBunchOfSpellsText( spell_name2, ret_text );
			if ( ret_text != "" )
			{
				text += ret_text; 
			}
			
			ret_text = "";
		}
		
		if ( thePlayer.HasBuff( EET_LukatielSword ) )
		{
			get_spellinfo_lukatiel( slot, ret_text );
			text += ret_text; 
		}
	}
	
	if ( slot == "none" )
	{
		text = "";
	}
	
	return result;
}

function Spells_getBunchOfSpellsText( spellname : name, out text : string )
{
	var ret_text									: string;

	collect_spell_info_by_item_BlackFire		( spellname, ret_text );
		text += ret_text;
		ret_text = "";
	collect_spell_info_by_item_FireGnosis		( spellname, ret_text );
		text += ret_text;
		ret_text = "";
	collect_spell_info_by_item_Permafrost		( spellname, ret_text );
		text += ret_text;
		ret_text = "";
	collect_spell_info_by_item_StoneEntity		( spellname, ret_text );
		text += ret_text;
		ret_text = "";
	collect_spell_info_by_item_IceEntity		( spellname, ret_text );
		text += ret_text;
		ret_text = "";
	collect_spell_info_by_item_FireEntity		( spellname, ret_text );
		text += ret_text;
		ret_text = "";
	collect_spell_info_by_item_GreatSwamp		( spellname, ret_text );
		text += ret_text;
		ret_text = "";
	collect_spell_info_by_item_Energy			( spellname, ret_text );
		text += ret_text;
		ret_text = "";
	collect_spell_info_by_item_ForestWitch		( spellname, ret_text );
		text += ret_text;
		ret_text = "";
	collect_spell_info_by_item_Beauty			( spellname, ret_text );
		text += ret_text;
		ret_text = "";
	collect_spell_info_by_item_GraveWarden		( spellname, ret_text );
		text += ret_text;
		ret_text = "";
	collect_spell_info_by_item_Transference	( spellname, ret_text );
		text += ret_text;
		ret_text = "";
	collect_spell_info_by_item_Carrying			( spellname, ret_text );
		text += ret_text;
		ret_text = "";
	collect_spell_info_by_item_WinterSouls		( spellname, ret_text );
		text += ret_text;
		ret_text = "";
	collect_spell_info_by_item_MeteorFire		( spellname, ret_text );
		text += ret_text;
		ret_text = "";
	collect_spell_info_by_item_MeteorFrost		( spellname, ret_text );
		text += ret_text;
		ret_text = "";
	collect_spell_info_by_item_WhiteSphere		( spellname, ret_text );
		text += ret_text;
		ret_text = "";
	collect_spell_info_by_item_Quileg			( spellname, ret_text );
		text += ret_text;
		ret_text = "";
	collect_spell_info_by_item_BloodMoon		( spellname, ret_text );
		text += ret_text;
		ret_text = "";
	collect_spell_info_by_item_Assassin			( spellname, ret_text );
		text += ret_text;
		ret_text = "";
	collect_spell_info_by_item_EyeOfTheStorm	( spellname, ret_text );
		text += ret_text;
		ret_text = "";
	collect_spell_info_by_item_ClearHorizon	( spellname, ret_text );
		text += ret_text;
		ret_text = "";
	collect_spell_info_by_item_OldGods			( spellname, ret_text );
		text += ret_text;
		ret_text = "";
	collect_spell_info_by_item_Lukatiel			( spellname, ret_text );
		text += ret_text;
		ret_text = "";
}