function Spells_checkAdditionalControls() : string
{
	var str							: SpellsStringsSC;
	var text, fontItemName			: string;
	var outKeys						: array<EInputKey>;
	var key							: EInputKey;

	str = GetMagicVigil().spellsStringStruct;

	fontItemName = "<font size=\"26\" color=\"#034077\">";
	
	if ( SPGetSpiritualBlade() )
	{
		text += fontItemName + GetLocStringByKeyExt( "spells_hitokiri_spell" ) +":" + "</font>";
		
		text += "<br/>";
		text += "<font face=\"$BoldFont\">";
		text += GetLocStringByKeyExt( "panel_groupname_fast_attack" );
		text += " + (" + GetLocStringByKeyExt("spells_theta_weapon_parry") + ")";
		text += "</font>";
		text += " | " + GetLocStringByKeyExt( "spells_hitokiri_blattack" );
		text += "<br/>";
		text += str.damage + ": " + GetLocStringByKeyExt( "spells_spiritual_blade_strong_attack" ) + " (" + "105%" + ")";

		text += "<br/>";
		text += "<font face=\"$BoldFont\">";
		text += GetLocStringByKeyExt( "panel_groupname_strong_attack" );
		text += " + (" + GetLocStringByKeyExt("spells_theta_weapon_parry") + ")";
		text += "</font>";
		text += " | " + GetLocStringByKeyExt( "spells_hitokiri_bhattack" );
		text += "<br/>";
		text += str.damage + ": " + GetLocStringByKeyExt( "spells_spiritual_blade_strong_attack" ) + " (" + "120%" + ")";
		
		text += "<br/>";
		text += "<font face=\"$BoldFont\">";
		text += GetLocStringByKeyExt( "panel_groupname_strong_attack" );
		text += " (" + GetLocStringByKeyExt( "ControlLayout_doubleTap" ) + ")";
		text += "</font>";
		text += " | " + GetLocStringByKeyExt( "spells_hitokiri_spell_action" );
		text += "<br/>";
		text += "(" + GetLocStringByKeyExt( "spells_hitokiri_spell_action_res" ) + ", " + GetLocStringByKeyExt( "spells_hitokiri_spell_action_res_sign" ) + ")";
		
		
		text += "<br/>";
		text += "<font face=\"$BoldFont\">";
		text += GetLocStringByKeyExt( "spells_hitokiri_sp_blade" );
		text += "</font>";
		
		outKeys.Clear();
		text += "<br/>";
		theInput.GetCurrentKeysForAction( 'SpellsManual', outKeys);
		key = outKeys[0];
		text += GetIconForKey( outKeys[0] );
		text += "<font face=\"$BoldFont\">";
		text += " + (" + GetLocStringByKeyExt("ControlLayout_Movement") + " " + GetLocStringByKeyExt("spells_theta_weapon_mup") + ")";
		text += "</font>";
		text += " | " + GetLocStringByKeyExt("spells_hitokiri_vampiric");
		text += "<br/>";
		text += "50%" + " " + str.damage + " " + GetLocStringByKeyExt("spells_hitokiri_against") + " " + GetLocStringByKeyExt("spells_hitokiri_targets");
		text += "<br/>";
		text += GetLocStringByKeyExt("spells_hitokiri_healing");

		
		outKeys.Clear();
		text += "<br/>";
		theInput.GetCurrentKeysForAction( 'SpellsManual', outKeys);
		key = outKeys[0];
		text += GetIconForKey( outKeys[0] );
		text += "<font face=\"$BoldFont\">";
		text += " + (" + GetLocStringByKeyExt("ControlLayout_Movement") + " " + GetLocStringByKeyExt("spells_theta_weapon_mdown") + ")";
		text += "</font>";
		text += " | " + GetLocStringByKeyExt("spells_hitokiri_spiritual");
		text += "<br/>";
		text += "200%" + " " + str.damage + " " + GetLocStringByKeyExt("spells_hitokiri_against") + " " + GetLocStringByKeyExt("spells_hitokiri_targets");
		text += "<br/>";
		text += "150%" + " " + GetLocStringByKeyExt("spells_hitokiri_incoming") + " " + str.damage;
		
		text += "<br/>";
		text += "<br/>";
	}
	
	if ( GetMagicDreamer().active )
	{
		text += fontItemName + GetLocStringByKeyExt( "item_name_spelltome_doll" ) +":" + "</font>";
		
		text += "<br/>";
		text += "<font face=\"$BoldFont\">";
		text += GetLocStringByKeyExt( "panel_groupname_fast_attack" );
		text += "</font>";
		text += " | " + GetLocStringByKeyExt( "spells_magical_doll_lattack" );
		
		text += "<br/>";
		text += "<font face=\"$BoldFont\">";
		text += GetLocStringByKeyExt( "panel_groupname_fast_attack" );
		text += " (" + GetLocStringByKeyExt( "ControlLayout_hold" ) + ")";
		text += "</font>";
		text += " | " + GetLocStringByKeyExt( "spells_magical_doll_lholdattack" );
		
		text += "<br/>";
		text += "<font face=\"$BoldFont\">";
		text += GetLocStringByKeyExt( "panel_groupname_strong_attack" );
		text += "</font>";
		text += " | " + GetLocStringByKeyExt( "spells_magical_doll_hattack" );
		
		text += "<br/>";
		text += "<font face=\"$BoldFont\">";
		text += GetLocStringByKeyExt( "panel_groupname_strong_attack" );
		text += " (" + GetLocStringByKeyExt( "ControlLayout_hold" ) + ")";
		text += "</font>";
		text += " | " + GetLocStringByKeyExt( "spells_magical_doll_hholdattack" );
		
		text += "<br/>";
		text += "<br/>";
	}
	
	if ( GetArdatBow().ardat_bow_active )
	{
		text += fontItemName + GetLocStringByKeyExt( "spells_ardat_bow" ) +":" + "</font>";
		
		//theInput.GetCurrentKeysForAction('Focus',outKeys);
		//theInput.GetPadKeysForAction('AttackLight',outKeys);
		
		outKeys.Clear();
		text += "<br/>";
				/*
				if ( theInput.LastUsedPCInput() )
				{
					theInput.GetPCKeysForAction('AttackWithAlternateLight', outKeys );
					key = outKeys[0];
					if ( key == IK_LeftMouse ) { key = IK_RightMouse; }
					else if ( key == IK_RightMouse ) { key = IK_LeftMouse; }
				}
				else
				{
					theInput.GetPadKeysForAction('AttackLight',outKeys);
					key = outKeys[0];
				}
				text += GetIconForKey( key) + " | " + GetLocStringByKeyExt( "ardat_bow_aim_shoot" );
				*/
		text += "<font face=\"$BoldFont\">";
		text += GetLocStringByKeyExt( "panel_groupname_fast_attack" );
		text += "</font>";
		text += " | " + GetLocStringByKeyExt( "ardat_bow_light_attack" );
		text += " (" + GetLocStringByKeyExt( "ardat_bow_light_attack_arrows" ) + ")";
		
		outKeys.Clear();
		text += "<br/>";
				/*
				if ( theInput.LastUsedPCInput() )
				{
					theInput.GetPCKeysForAction('AttackWithAlternateHeavy', outKeys );
					key = outKeys[0];
					if ( key == IK_RightMouse ) { key = IK_LeftMouse; }
					else if ( key == IK_LeftMouse ) { key = IK_RightMouse; }
				}
				else
				{
					theInput.GetPadKeysForAction('AttackHeavy',outKeys);
					key = outKeys[0];
				}
				text += GetIconForKey( key ) + " | " + GetLocStringByKeyExt( "ardat_bow_cancel" );
				*/
		text += "<font face=\"$BoldFont\">";
		text += GetLocStringByKeyExt( "panel_groupname_strong_attack" );
		text += "</font>";
		text += " | " + GetLocStringByKeyExt( "ardat_bow_heavy_attack" );
		text += " (" + GetLocStringByKeyExt( "ardat_bow_heavy_attack_arrows" ) + ")";
		
		outKeys.Clear();
		text += "<br/>";
		theInput.GetCurrentKeysForAction( GetArdatBow().focus_action_key, outKeys);
		key = outKeys[0];
		text += GetIconForKey( outKeys[0] ) + " (" +  GetLocStringByKeyExt( "spells_custombook_tooltip_change_hold" ) +")" + " | " + GetLocStringByKeyExt( "ardat_bow_focus" );
		
		text += "<br/>";
		text += "<font face=\"$BoldFont\">" + GetLocStringByKeyExt( "ardat_bow_force_cancel_acts" ) + "</font>";
		text += " - " + GetLocStringByKeyExt( "ardat_bow_force_cancel" );
		
		text += "<br/>";
		text += "<font face=\"$BoldFont\" color=\"#ca3517\">" + GetLocStringByKeyExt( "ardat_bow_damage_new" ) + "</font>";
		
		text += "<br/>";		
		text += GetLocStringByKeyExt( "ardat_bow_base_dmg" ) + " = " + get_swords_damage_heavy( 0, true );		// debug
		
		text += "<br/>";
		text += "<br/>";
	}

	if ( GetMagicAddCombat().active )
	{
		if ( GetMagicAddCombat().GetCurrentStateName() == 'Magic_AdditionalCombat_Spear' )
		{
			text += fontItemName + GetLocStringByKeyExt( "spells_theta_weapon_spell" ) +":" + "</font>";
			//text += fontItemName + " Theta Spear" +":" + "</font>";
			
			text += "<br/>";
			text += "<font face=\"$BoldFont\">";
			text += GetLocStringByKeyExt( "panel_groupname_fast_attack" );
			text += "</font>";
			text += " | " + GetLocStringByKeyExt( "spells_theta_weapon_sattack" );
			
			text += "<br/>";
			text += "<font face=\"$BoldFont\">";
			text += GetLocStringByKeyExt( "panel_groupname_fast_attack" );
			text += " (" + GetLocStringByKeyExt( "ControlLayout_doubleTap" ) + ")";
			text += "</font>";
			text += " | " + GetLocStringByKeyExt( "spells_theta_weapon_fattack" );
			
			text += "<br/>";
			text += "<font face=\"$BoldFont\">";
			text += GetLocStringByKeyExt( "panel_groupname_strong_attack" );
			text += "</font>";
			text += " | " + GetLocStringByKeyExt( "spells_theta_weapon_lattack" );
			
			text += "<br/>";
			text += "<font face=\"$BoldFont\">";
			text += GetLocStringByKeyExt( "panel_groupname_strong_attack" );
			text += " (" + GetLocStringByKeyExt( "ControlLayout_doubleTap" ) + ")";
			text += "</font>";
			text += " | " + GetLocStringByKeyExt( "spells_theta_weapon_mattack" );
			
			text += "<br/>";
			text += "<font face=\"$BoldFont\">";
			text += GetLocStringByKeyExt( "spells_special_requirement" );
			text += "</font>";
			
			outKeys.Clear();
			text += "<br/>";
			theInput.GetCurrentKeysForAction( 'SpellsManual', outKeys);
			key = outKeys[0];
			text += GetIconForKey( outKeys[0] );
			text += "<font face=\"$BoldFont\">";
			text += " + (" + GetLocStringByKeyExt("ControlLayout_Movement") + " " + GetLocStringByKeyExt("spells_theta_weapon_mup") + ")";
			text += "</font>";
			text += " | " + GetLocStringByKeyExt("spells_theta_weapon_scombo");
			
			outKeys.Clear();
			text += "<br/>";
			theInput.GetCurrentKeysForAction( 'SpellsManual', outKeys);
			key = outKeys[0];
			text += GetIconForKey( outKeys[0] );
			text += "<font face=\"$BoldFont\">";
			text += " + (" + GetLocStringByKeyExt("ControlLayout_Movement") + " " + GetLocStringByKeyExt("spells_theta_weapon_mdown") + ")";
			text += "</font>";
			text += " | " + GetLocStringByKeyExt("spells_theta_weapon_sthrow");
			
			outKeys.Clear();
			text += "<br/>";
			theInput.GetCurrentKeysForAction( 'SpellsManual', outKeys);
			key = outKeys[0];
			text += GetIconForKey( outKeys[0] );
			text += "<font face=\"$BoldFont\">";
			text += " + (" + GetLocStringByKeyExt("spells_theta_weapon_parry") + ")";
			text += "</font>";
			text += " | " + GetLocStringByKeyExt("spells_theta_weapon_ssweep");
			
			text += "<br/>";
			//text += "<br/>";
		}
		else
		if ( GetMagicAddCombat().GetCurrentStateName() == 'Magic_AdditionalCombat_Blades' )
		{
			text += fontItemName + GetLocStringByKeyExt( "spells_ephemeral_blades_spell" ) +":" + "</font>";
			
			text += "<br/>";
			text += "<font face=\"$BoldFont\">";
			text += GetLocStringByKeyExt( "panel_groupname_fast_attack" );
			text += "</font>";
			text += " | " + GetLocStringByKeyExt( "spells_ephemeral_blades_lattack" );
			
			text += "<br/>";
			text += "<font face=\"$BoldFont\">";
			text += GetLocStringByKeyExt( "panel_groupname_fast_attack" );
			text += " (" + GetLocStringByKeyExt( "ControlLayout_doubleTap" ) + ")";
			text += "</font>";
			text += " | " + GetLocStringByKeyExt( "spells_ephemeral_blades_ldtattack" );
			
			text += "<br/>";
			text += "<font face=\"$BoldFont\">";
			text += GetLocStringByKeyExt( "panel_groupname_strong_attack" );
			text += "</font>";
			text += " | " + GetLocStringByKeyExt( "spells_ephemeral_blades_hattack" );
			
			text += "<br/>";
			text += "<font face=\"$BoldFont\">";
			text += GetLocStringByKeyExt( "panel_groupname_strong_attack" );
			text += " (" + GetLocStringByKeyExt( "ControlLayout_doubleTap" ) + ")";
			text += "</font>";
			text += " | " + GetLocStringByKeyExt( "spells_ephemeral_blades_hdtattack" );
			
			text += "<br/>";
			text += "<font face=\"$BoldFont\">";
			text += GetLocStringByKeyExt( "spells_special_requirement" );
			text += "</font>";
			
			outKeys.Clear();
			text += "<br/>";
			theInput.GetCurrentKeysForAction( 'SpellsManual', outKeys);
			key = outKeys[0];
			text += GetIconForKey( outKeys[0] );
			text += "<font face=\"$BoldFont\">";
			text += " + (" + GetLocStringByKeyExt("ControlLayout_Movement") + " " + GetLocStringByKeyExt("spells_theta_weapon_mup") + ")";
			text += "</font>";
			text += " | " + GetLocStringByKeyExt("spells_ephemeral_blades_combo");
			
			outKeys.Clear();
			text += "<br/>";
			theInput.GetCurrentKeysForAction( 'SpellsManual', outKeys);
			key = outKeys[0];
			text += GetIconForKey( outKeys[0] );
			text += "<font face=\"$BoldFont\">";
			text += " + (" + GetLocStringByKeyExt("ControlLayout_Movement") + " " + GetLocStringByKeyExt("spells_theta_weapon_mdown") + ")";
			text += "</font>";
			text += " | " + GetLocStringByKeyExt("spells_ephemeral_blades_approach");
			
			outKeys.Clear();
			text += "<br/>";
			theInput.GetCurrentKeysForAction( 'SpellsManual', outKeys);
			key = outKeys[0];
			text += GetIconForKey( outKeys[0] );
			text += "<font face=\"$BoldFont\">";
			text += " + (" + GetLocStringByKeyExt("spells_theta_weapon_parry") + ")";
			text += "</font>";
			text += " | " + GetLocStringByKeyExt("spells_ephemeral_blades_sweep");
			
			text += "<br/>";
			//text += "<br/>";
		}
	}

	return text;
}

function checkQuickSlotSpells( item_name_quick : name ) : string
{
	var text, fontItemName			: string;

	fontItemName = "<font size=\"26\" color=\"#034077\">";

	if ( item_name_quick == 'black_tome' )
		{
			text += "<br/>";
			text += fontItemName + GetLocStringByKeyExt( "item_name_black_tome" ) + "</font>";
			
			text += "<br/>" + GetLocStringByKeyExt( "skill_name_magic_3" ) + "	: ";
			text += GetLocStringByKeyExt( "spells_black_fire_trap" );
			
			text += "<br/>" + GetLocStringByKeyExt( "skill_name_magic_4" ) + "	: ";
			text += GetLocStringByKeyExt( "spells_black_fire_shield" );
			
			text += "<br/>" + GetLocStringByKeyExt( "skill_name_magic_2" ) + "	: ";
			text += GetLocStringByKeyExt( "spells_black_fire_stream" );
			
			text += "<br/>" + GetLocStringByKeyExt( "skill_name_magic_5" ) + "	: ";
			text += GetLocStringByKeyExt( "spells_black_fire_projectile" );
			
			text += "<br/>" + GetLocStringByKeyExt( "skill_name_magic_1" ) + "	: ";
			text += GetLocStringByKeyExt( "spells_black_fire_cone" );
		}
	else if ( item_name_quick == 'fireyrden_tome' )
		{
			text += "<br/>";
			text += fontItemName + GetLocStringByKeyExt( "item_name_fireyrden_tome" ) + "</font>";
			
			text += "<br/>" + GetLocStringByKeyExt( "skill_name_magic_3" ) + "	: ";
			text += GetLocStringByKeyExt( "spells_fire_gnosis_trap" );
			
			text += "<br/>" + GetLocStringByKeyExt( "skill_name_magic_4" ) + "	: ";
			text += GetLocStringByKeyExt( "spells_fire_gnosis_fireflies" );
			
			text += "<br/>" + GetLocStringByKeyExt( "skill_name_magic_2" ) + "	: ";
			text += GetLocStringByKeyExt( "spells_fire_gnosis_stream" );
			
			text += "<br/>" + GetLocStringByKeyExt( "skill_name_magic_5" ) + "	: ";
			text += GetLocStringByKeyExt( "spells_fire_gnosis_fireball" );
			
			text += "<br/>" + GetLocStringByKeyExt( "skill_name_magic_1" ) + "	: ";
			text += GetLocStringByKeyExt( "spells_fire_gnosis_cone" );
		}
	else if ( item_name_quick == 'permafrost_tome' )
		{
			text += "<br/>";
			text += fontItemName + GetLocStringByKeyExt( "item_name_permafrost_tome" ) + "</font>";
			
			text += "<br/>" + GetLocStringByKeyExt( "skill_name_magic_3" ) + "	: ";
			text += GetLocStringByKeyExt( "spells_permafrost_trap" );
			
			text += "<br/>" + GetLocStringByKeyExt( "skill_name_magic_4" ) + "	: ";
			text += GetLocStringByKeyExt( "spells_permafrost_hybernation" );
			
			text += "<br/>" + GetLocStringByKeyExt( "skill_name_magic_2" ) + "	: ";
			text += GetLocStringByKeyExt( "spells_permafrost_stream_spell" );
			
			text += "<br/>" + GetLocStringByKeyExt( "skill_name_magic_5" ) + "	: ";
			text += GetLocStringByKeyExt( "spells_permafrost_spear" );
			
			text += "<br/>" + GetLocStringByKeyExt( "skill_name_magic_1" ) + "	: ";
			text += GetLocStringByKeyExt( "spells_permafrost_cone" );
		}
	else if ( item_name_quick == 'necro_tome' )
		{
			text += "<br/>";
			text += fontItemName + GetLocStringByKeyExt( "item_name_necro_tome" ) + "</font>";
			
			text += "<br/>" + GetLocStringByKeyExt( "skill_name_magic_3" ) + "	: ";
			text += GetLocStringByKeyExt( "spells_stone_golem" );
			
			text += "<br/>" + GetLocStringByKeyExt( "skill_name_magic_2" ) + "	: ";
			text += GetLocStringByKeyExt( "spells_stone_line" );
			
			text += "<br/>" + GetLocStringByKeyExt( "skill_name_magic_5" ) + "	: ";
			text += GetLocStringByKeyExt( "spells_stone_projectile" );
			
			text += "<br/>" + GetLocStringByKeyExt( "skill_name_magic_1" ) + "	: ";
			text += GetLocStringByKeyExt( "spells_stone_area" );
		}
	else if ( item_name_quick == 'igolem_tome' )
		{
			text += "<br/>";
			text += fontItemName + GetLocStringByKeyExt( "item_name_igolem_tome" ) + "</font>";
			
			text += "<br/>" + GetLocStringByKeyExt( "skill_name_magic_3" ) + "	: ";
			text += GetLocStringByKeyExt( "spells_ice_golem" );
			
			text += "<br/>" + GetLocStringByKeyExt( "skill_name_magic_2" ) + "	: ";
			text += GetLocStringByKeyExt( "spells_ice_line" );
			
			text += "<br/>" + GetLocStringByKeyExt( "skill_name_magic_5" ) + "	: ";
			text += GetLocStringByKeyExt( "spells_iceentity_projectile" );
			
			text += "<br/>" + GetLocStringByKeyExt( "skill_name_magic_1" ) + "	: ";
			text += GetLocStringByKeyExt( "spells_ice_area" );
		}
	else if ( item_name_quick == 'fgolem_tome' )
		{
			text += "<br/>";
			text += fontItemName + GetLocStringByKeyExt( "item_name_fgolem_tome" ) + "</font>";
			
			text += "<br/>" + GetLocStringByKeyExt( "skill_name_magic_3" ) + "	: ";
			text += GetLocStringByKeyExt( "spells_fire_golem" );
			
			text += "<br/>" + GetLocStringByKeyExt( "skill_name_magic_2" ) + "	: ";
			text += GetLocStringByKeyExt( "spells_fire_line" );
							
			text += "<br/>" + GetLocStringByKeyExt( "skill_name_magic_5" ) + "	: ";
			text += GetLocStringByKeyExt( "spells_fireentity_projectile" );
			
			text += "<br/>" + GetLocStringByKeyExt( "skill_name_magic_1" ) + "	: ";
			text += GetLocStringByKeyExt( "spells_fire_area" );
		}
	else if ( item_name_quick == 'poisonyrden_tome' )
		{
			text += "<br/>";
			text += fontItemName + GetLocStringByKeyExt( "item_name_poisonyrden_tome" ) + "</font>";
			
			text += "<br/>" + GetLocStringByKeyExt( "skill_name_magic_3" ) + "	: ";
			text += GetLocStringByKeyExt( "spells_great_swamp_trap" );

			text += "<br/>" + GetLocStringByKeyExt( "skill_name_magic_4" ) + "	: ";
			text += GetLocStringByKeyExt( "spells_great_swamp_blade" );

			text += "<br/>" + GetLocStringByKeyExt( "skill_name_magic_2" ) + "	: ";
			text += GetLocStringByKeyExt( "spells_great_swamp_stream" );
			
			text += "<br/>" + GetLocStringByKeyExt( "skill_name_magic_5" ) + "	: ";
			text += GetLocStringByKeyExt( "spells_great_swamp_venom" );
			
			text += "<br/>" + GetLocStringByKeyExt( "skill_name_magic_1" ) + "	: ";
			text += GetLocStringByKeyExt( "spells_great_swamp_cone" );
		}
	else if ( item_name_quick == 'elaxii_tome' )
		{
			text += "<br/>";
			text += fontItemName + GetLocStringByKeyExt( "item_name_elaxii_tome" ) + "</font>";
			
			text += "<br/>" + GetLocStringByKeyExt( "skill_name_magic_3" ) + "	: ";
			text += GetLocStringByKeyExt( "spells_energy_circle" );
			
			text += "<br/>" + GetLocStringByKeyExt( "skill_name_magic_4" ) + "	: ";
			text += GetLocStringByKeyExt( "spells_energy_shield" );
			
			text += "<br/>" + GetLocStringByKeyExt( "skill_name_magic_2" ) + "	: ";
			text += GetLocStringByKeyExt( "spells_energy_stream" );
			
			text += "<br/>" + GetLocStringByKeyExt( "skill_name_magic_5" ) + "	: ";
			text += GetLocStringByKeyExt( "spells_energy_lightning" );
			
			text += "<br/>" + GetLocStringByKeyExt( "skill_name_magic_1" ) + "	: ";
			text += GetLocStringByKeyExt( "spells_energy_cone" );
		}
	else if ( item_name_quick == 'witch_tome' )
		{
			text += "<br/>";
			text += fontItemName + GetLocStringByKeyExt( "item_name_witch_tome" ) + "</font>";
			
			text += "<br/>" + GetLocStringByKeyExt( "skill_name_magic_3" ) + "	: ";
			text += GetLocStringByKeyExt( "spells_black_panther" );
			
			text += "<br/>" + GetLocStringByKeyExt( "skill_name_magic_5" ) + "	: ";
			text += GetLocStringByKeyExt( "spells_witch_root" );
			
			text += "<br/>" + GetLocStringByKeyExt( "skill_name_magic_1" ) + "	: ";
			text += GetLocStringByKeyExt( "spells_rootstrain" );
		}
	else if ( item_name_quick == 'slow_tome' )
		{
			text += "<br/>";
			text += fontItemName + GetLocStringByKeyExt( "item_name_slow_tome" ) + "</font>";
			
			text += "<br/>" + GetLocStringByKeyExt( "skill_name_magic_3" ) + "	: ";
			text += GetLocStringByKeyExt( "spells_arena_of_dancers" );
			
			text += "<br/>" + GetLocStringByKeyExt( "skill_name_magic_4" ) + "	: ";
			text += GetLocStringByKeyExt( "spells_death_from_behind" );
			
			text += "<br/>" + GetLocStringByKeyExt( "skill_name_magic_2" ) + "	: ";
			text += GetLocStringByKeyExt( "spells_moon_dagger_spell" );
			
			text += "<br/>" + GetLocStringByKeyExt( "skill_name_magic_5" ) + "	: ";
			text += GetLocStringByKeyExt( "spells_ardat_bow" );
			
			text += "<br/>" + GetLocStringByKeyExt( "skill_name_magic_1" ) + "	: ";
			text += GetLocStringByKeyExt( "spells_sand_pillars_spell" );
		}
	else if ( item_name_quick == 'ghost_tome' )
		{
			text += "<br/>";
			text += fontItemName + GetLocStringByKeyExt( "item_name_ghost_tome" ) + "</font>";
			
			text += "<br/>" + GetLocStringByKeyExt( "skill_name_magic_3" ) + "	: ";
			text += GetLocStringByKeyExt( "spells_torn_veil" );
			
			text += "<br/>" + GetLocStringByKeyExt( "skill_name_magic_4" ) + "	: ";
			text += GetLocStringByKeyExt( "spells_abyss_watcher" );
			
			text += "<br/>" + GetLocStringByKeyExt( "skill_name_magic_5" ) + "	: ";
			text += GetLocStringByKeyExt( "spells_exile_spell" );
			
			text += "<br/>" + GetLocStringByKeyExt( "skill_name_magic_1" ) + "	: ";
			text += GetLocStringByKeyExt( "spells_grave_flame" );
		}
	else if ( item_name_quick == 'teleport_tome' )
		{
			text += "<br/>";
			text += fontItemName + GetLocStringByKeyExt( "item_name_teleport_tome" ) + "</font>";
			
			text += "<br/>" + GetLocStringByKeyExt( "skill_name_magic_3" ) + "	: ";
			text += GetLocStringByKeyExt( "spells_teleportation_spell" );
			
			text += "<br/>" + GetLocStringByKeyExt( "skill_name_magic_4" ) + "	: ";
			text += GetLocStringByKeyExt( "spells_space_distort_spell" );
			
			text += "<br/>" + GetLocStringByKeyExt( "skill_name_magic_2" ) + "	: ";
			text += GetLocStringByKeyExt( "spells_death_harbinger" );
			
			text += "<br/>" + GetLocStringByKeyExt( "skill_name_magic_5" ) + "	: ";
			text += GetLocStringByKeyExt( "spells_theta_weapon_spell" );
			
			text += "<br/>" + GetLocStringByKeyExt( "skill_name_magic_1" ) + "	: ";
			text += GetLocStringByKeyExt( "spells_transference_spell" );
		}
	else if ( item_name_quick == 'weight_tome' )
		{
			text += "<br/>";
			text += fontItemName + GetLocStringByKeyExt( "item_name_weight_tome" ) + "</font>";
			
			text += "<br/>" + GetLocStringByKeyExt( "skill_name_magic_3" ) + "	: ";
			text += GetLocStringByKeyExt( "spells_void_book_spell" );
			
			text += "<br/>" + GetLocStringByKeyExt( "skill_name_magic_2" ) + "	: ";
			text += GetLocStringByKeyExt( "spells_light_source_spell" );
			
			text += "<br/>" + GetLocStringByKeyExt( "skill_name_magic_1" ) + "   : ";
			text += GetLocStringByKeyExt( "spells_seeker_spell" );
			
			text += "<br/>" + GetLocStringByKeyExt( "spells_other_signs" ) + "   : ";
			text += GetLocStringByKeyExt( "spells_carry_spell" );
		}
		
	return text;
}

function Spells_checkTrophySpells( item_name_trophy : name ) : string
{
	var text, fontItemName			: string;

	fontItemName = "<font size=\"26\" color=\"#034077\">";

	if ( item_name_trophy == 'neverwinter_tome' )
		{
			text += "<br/>";
			text += fontItemName + GetLocStringByKeyExt( "item_name_neverwinter_tome" ) + "</font>";
			
			text += "<br/>" + GetLocStringByKeyExt( "skill_name_magic_3" ) + "	: ";
			text += GetLocStringByKeyExt( "spells_winter_souls_tornado" );
			
			text += "<br/>" + GetLocStringByKeyExt( "skill_name_magic_4" ) + "	: ";
			text += GetLocStringByKeyExt( "spells_winter_souls_shield" );
			
			text += "<br/>" + GetLocStringByKeyExt( "skill_name_magic_2" ) + "	: ";
			text += GetLocStringByKeyExt( "spells_winter_souls_stream" );
			
			
			text += "<br/>" + GetLocStringByKeyExt( "skill_name_magic_5" ) + "	: ";
			text += GetLocStringByKeyExt( "spells_winter_souls_cone" );
			
			text += "<br/>" + GetLocStringByKeyExt( "skill_name_magic_1" ) + "	: ";
			text += GetLocStringByKeyExt( "spells_winter_souls_blast" );
		}
	else if ( item_name_trophy == 'meteorfire_tome' )
		{
			text += "<br/>";
			text += fontItemName + GetLocStringByKeyExt( "item_name_meteorfire_tome" ) + "</font>";
			
			text += "<br/>" + GetLocStringByKeyExt( "skill_name_magic_2" ) + "	: ";
			text += GetLocStringByKeyExt( "spells_meteor_fire_blade" );
			
			text += "<br/>" + GetLocStringByKeyExt( "spells_other_signs" ) + "	: ";
			text += GetLocStringByKeyExt( "spells_meteor_fire" );
		}
	else if ( item_name_trophy == 'meteorice_tome' )
		{
			text += "<br/>";
			text += fontItemName + GetLocStringByKeyExt( "item_name_meteorice_tome" ) + "</font>";
			
			text += "<br/>" + GetLocStringByKeyExt( "skill_name_magic_2" ) + "	: ";
			text += GetLocStringByKeyExt( "spells_meteor_frost_blade" );
			
			text += "<br/>" + GetLocStringByKeyExt( "spells_other_signs" ) + "	: ";
			text += GetLocStringByKeyExt( "spells_meteor_frost" );
		}
	else if ( item_name_trophy == 'iceblast_tome' )
		{
			text += "<br/>";
			text += fontItemName + GetLocStringByKeyExt( "item_name_iceblast_tome" ) + "</font>";

			text += "<br/>" + GetLocStringByKeyExt( "skill_name_magic_2" ) + "	: ";
			text += GetLocStringByKeyExt( "spells_iceblast_blade" );
			
			text += "<br/>" + GetLocStringByKeyExt( "spells_other_signs" ) + "	: ";
			text += GetLocStringByKeyExt( "spells_iceblast" );
		}
	else if ( item_name_trophy == 'fire2_tome' )
		{
			text += "<br/>";
			text += fontItemName + GetLocStringByKeyExt( "item_name_fire2_tome" ) + "</font>";
			
			text += "<br/>" + GetLocStringByKeyExt( "skill_name_magic_3" ) + "	: ";
			text += GetLocStringByKeyExt( "spells_fire_vortex" );
			
			text += "<br/>" + GetLocStringByKeyExt( "skill_name_magic_4" ) + "	: ";
			text += GetLocStringByKeyExt( "spells_quileg_shield" );
			
			text += "<br/>" + GetLocStringByKeyExt( "skill_name_magic_2" ) + "	: ";
			text += GetLocStringByKeyExt( "spells_quileg_stream" );
			
			text += "<br/>" + GetLocStringByKeyExt( "skill_name_magic_5" ) + "	: ";
			text += GetLocStringByKeyExt( "spells_quileg_meteors" );
			
			text += "<br/>" + GetLocStringByKeyExt( "skill_name_magic_1" ) + "	: ";
			text += GetLocStringByKeyExt( "spells_quileg_blast" );
		}
	else if ( item_name_trophy == 'gwin_tome' )
		{
			text += "<br/>";
			text += fontItemName + GetLocStringByKeyExt( "item_name_gwin_tome" ) + "</font>";
			
			text += "<br/>" + GetLocStringByKeyExt( "skill_name_magic_3" ) + "	: ";
			text += GetLocStringByKeyExt( "spells_old_gods_storm" );
			
			text += "<br/>" + GetLocStringByKeyExt( "skill_name_magic_4" ) + "	: ";
			text += GetLocStringByKeyExt( "spells_ardent" );
			
			text += "<br/>" + GetLocStringByKeyExt( "skill_name_magic_2" ) + "	: ";
			text += GetLocStringByKeyExt( "spells_old_gods_stream" );
			
			text += "<br/>" + GetLocStringByKeyExt( "skill_name_magic_5" ) + "	: ";
			text += GetLocStringByKeyExt( "spells_sunspear" );
			
			text += "<br/>" + GetLocStringByKeyExt( "skill_name_magic_1" ) + "	: ";
			text += GetLocStringByKeyExt( "spells_electric_blast" );
		}
	else if ( item_name_trophy == 'sword_tome' )
		{
			text += "<br/>";
			text += fontItemName + GetLocStringByKeyExt( "item_name_sword_tome" ) + "</font>";
			
			if ( !thePlayer.HasBuff( EET_LukatielSword ) )
			{
				text += "<br/>" + GetLocStringByKeyExt( "spells_any_sign" ) + "	: ";
				text += GetLocStringByKeyExt( "spells_lukatiel_sword" );
			}
			else
			{
				text += "<br/>" + GetLocStringByKeyExt( "skill_name_magic_3" ) + "	: ";
				text += GetLocStringByKeyExt( "spells_sword_yrden_cone" );
				
				text += "<br/>" + GetLocStringByKeyExt( "skill_name_magic_4" ) + "	: ";
				text += GetLocStringByKeyExt( "spells_sword_quen_cone" );
				
				text += "<br/>" + GetLocStringByKeyExt( "skill_name_magic_2" ) + "	: ";
				text += GetLocStringByKeyExt( "spells_sword_igni_cone" );
				
				text += "<br/>" + GetLocStringByKeyExt( "skill_name_magic_5" ) + "	: ";
				text += GetLocStringByKeyExt( "spells_sword_axii_cone" );
				
				text += "<br/>" + GetLocStringByKeyExt( "skill_name_magic_1" ) + "	: ";
				text += GetLocStringByKeyExt( "spells_sword_aard_cone" );
							
				text += "<br/><br/>" + GetLocStringByKeyExt( "spells_lukatiel_sword_add" );
			}
		}
	else if ( item_name_trophy == 'vampire_tome' )
		{
			text += "<br/>";
			text += fontItemName + GetLocStringByKeyExt( "item_name_vampire_tome" ) + "</font>";
			
			text += "<br/>" + GetLocStringByKeyExt( "skill_name_magic_3" ) + "	: ";
			text += GetLocStringByKeyExt( "spells_blood_moon_trap" );
			
			text += "<br/>" + GetLocStringByKeyExt( "skill_name_magic_4" ) + "	: ";
			text += GetLocStringByKeyExt( "spells_pure_existence" );
			
			text += "<br/>" + GetLocStringByKeyExt( "skill_name_magic_2" ) + "	: ";
			text += GetLocStringByKeyExt( "spells_vampiric_flame_blade" );
			
			text += "<br/>" + GetLocStringByKeyExt( "skill_name_magic_5" ) + "	: ";
			text += GetLocStringByKeyExt( "spells_valerie_devour" );
			
			text += "<br/>" + GetLocStringByKeyExt( "skill_name_magic_1" ) + "	: ";
			text += GetLocStringByKeyExt( "spells_blood_cone" );
			
		}
	else if ( item_name_trophy == 'assassin_tome' )
		{
			text += "<br/>";
			text += fontItemName + GetLocStringByKeyExt( "item_name_assassin_tome" ) + "</font>";
			
			text += "<br/>" + GetLocStringByKeyExt( "skill_name_magic_3" ) + "	: ";
			text += GetLocStringByKeyExt( "spells_assassin_tornado" );
			
			text += "<br/>" + GetLocStringByKeyExt( "skill_name_magic_2" ) + "	: ";
			text += GetLocStringByKeyExt( "spells_assassin_execution" );
			
			text += "<br/>" + GetLocStringByKeyExt( "skill_name_magic_4" ) + "	: ";
			text += GetLocStringByKeyExt( "spells_assassin_bless" );
			
			text += "<br/>" + GetLocStringByKeyExt( "skill_name_magic_5" ) + "	: ";
			text += GetLocStringByKeyExt( "spells_assassin_curse" );
			
			text += "<br/>" + GetLocStringByKeyExt( "skill_name_magic_1" ) + "	: ";
			text += GetLocStringByKeyExt( "spells_assassin_chain" );
		}
	else if ( item_name_trophy == 'aardslow_tome' )
		{
			text += "<br/>";
			text += fontItemName + GetLocStringByKeyExt( "item_name_aardslow_tome" ) + "</font>";
			
			text += "<br/>" + GetLocStringByKeyExt( "skill_name_magic_2" ) + "	: ";
			text += GetLocStringByKeyExt( "spells_ephemeral_blades_spell" );
			
			text += "<br/>" + GetLocStringByKeyExt( "skill_name_magic_5" ) + "	: ";
			text += GetLocStringByKeyExt( "spells_zeitgeist" );
			
			text += "<br/>" + GetLocStringByKeyExt( "skill_name_magic_1" ) + "	: ";
			text += GetLocStringByKeyExt( "spells_dead_time" );
			
			text += "<br/>" + GetLocStringByKeyExt( "spells_other_signs" ) + "	: ";
			text += GetLocStringByKeyExt( "spells_storm_slow" );
		}
	else if ( item_name_trophy == 'invisible_tome' )
		{
			text += "<br/>";
			text += fontItemName + GetLocStringByKeyExt( "item_name_invisible_tome" ) + "</font>";
			
			text += "<br/>" + GetLocStringByKeyExt( "skill_name_magic_2" ) + "	: ";
			text += GetLocStringByKeyExt( "spells_ulacile_blade_spell" );

			text += "<br/>" + GetLocStringByKeyExt( "skill_name_magic_5" ) + "	: ";
			text += GetLocStringByKeyExt( "spells_hitokiri_spell" );

			text += "<br/>" + GetLocStringByKeyExt( "skill_name_magic_1" ) + "	: ";
			text += GetLocStringByKeyExt( "spells_hook_spell" );

			text += "<br/>" + GetLocStringByKeyExt( "spells_other_signs" ) + "	: ";
			text += GetLocStringByKeyExt( "spells_invisibility_spell" );
		}
		
	return text;
}

function Spells_checkManualAiming( tier1 : bool, item_name_quick : name, optional scrolling : bool ) : string	// NEXTGEN
{	
	var i 									: int;
	var text, fontItemName				: string;
	var aiming_spells						: array<name>;
	
	fontItemName = "<font size=\"26\" color=\"#034077\">";
	
	check_ma_spells( scrolling );		// NEXTGEN
	aiming_spells = GetMagicVigil().manual_aim_spells;
	if ( aiming_spells.Size()>0 && ( tier1 || item_name_quick == 'safe_tome' ) )
	{
		text += "<br/>";
		text += fontItemName + GetLocStringByKeyExt( "spells_manual_aiming_descr" ) + ":" + "</font>";
		
		for( i=0; i<aiming_spells.Size(); i+=1 )
		{
			switch( aiming_spells[i] )
			{
				case 'stone_proj_aim':
					{
						text += "<br/>- " + GetLocStringByKeyExt( "spells_stone_projectile" );
						/*text += "<br/>" + fontDamage + "(" 
								+ GetLocStringByKeyExt( "spells_damages_damage" ) + ": " 
								+ GetLocStringByKeyExt( "spells_elemental_damage" )
								+ ")" + "</font>";*/
					}
					break;
				case 'fire_granade_aim':
					{
						text += "<br/>- " + GetLocStringByKeyExt( "spells_fireentity_projectile" );
						/*text += "<br/>" + fontDamage + "(" 
								+ GetLocStringByKeyExt( "spells_damages_damage" ) + ": " 
								+ GetLocStringByKeyExt( "spells_fire_damage" )
								+ ")" + "</font>";*/
					}
					break;
				case 'ice_spear_aim':
					{
						text += "<br/>- " + GetLocStringByKeyExt( "spells_iceentity_projectile" );
						/*text += "<br/>" + fontDamage + "(" 
								+ GetLocStringByKeyExt( "spells_damages_damage" ) + ": " 
								+ GetLocStringByKeyExt( "spells_elemental_damage" )  + ", "
								+ GetLocStringByKeyExt( "spells_frost_damage" )
								+ ")" + "</font>";*/
					}
					break;
				case 'gnosis_fireball_aim':
					{
						text += "<br/>- " + GetLocStringByKeyExt( "spells_fire_gnosis_fireball" );
						/*text += "<br/>" + fontDamage + "(" 
								+ GetLocStringByKeyExt( "spells_damages_damage" ) + ": " 
								+ GetLocStringByKeyExt( "spells_fire_damage" )
								+ ")" + "</font>";*/
					}
					break;
				case 'gnosis_trap_aim':
					{
						text += "<br/>- " + GetLocStringByKeyExt( "spells_fire_gnosis_trap" );
						/*text += "<br/>" + fontDamage + "(" 
								+ GetLocStringByKeyExt( "spells_damages_damage" ) + ": " 
								+ GetLocStringByKeyExt( "spells_fire_damage" )
								+ ")" + "</font>";*/
					}
					break;
				case 'swamp_fireball_aim':
					{
						text += "<br/>- " + GetLocStringByKeyExt( "spells_great_swamp_venom" );
						/*text += "<br/>" + fontDamage + "(" 
								+ GetLocStringByKeyExt( "spells_damages_damage" ) + ": " 
								+ GetLocStringByKeyExt( "spells_poison_damage" )
								+ ")" + "</font>";*/
					}
					break;
				case 'swamp_trap_aim':
					{
						text += "<br/>- " + GetLocStringByKeyExt( "spells_great_swamp_trap" );
						/*text += "<br/>" + fontDamage + "(" 
								+ GetLocStringByKeyExt( "spells_damages_damage" ) + ": " 
								+ GetLocStringByKeyExt( "spells_poison_damage" )  + ", "
								+ GetLocStringByKeyExt( "spells_fire_damage" )
								+ ")" + "</font>";*/
					}
					break;
				case 'frost_ball_aim':
					{
						text += "<br/>- " + GetLocStringByKeyExt( "spells_permafrost_spear" );
						/*text += "<br/>" + fontDamage + "(" 
								+ GetLocStringByKeyExt( "spells_damages_damage" ) + ": " 
								+ GetLocStringByKeyExt( "spells_frost_damage" )
								+ ")" + "</font>";*/
					}
					break;
				case 'frost_trap_aim':
					{
						text += "<br/>- " + GetLocStringByKeyExt( "spells_permafrost_trap" );
						/*text += "<br/>" + fontDamage + "(" 
								+ GetLocStringByKeyExt( "spells_damages_damage" ) + ": " 
								+ GetLocStringByKeyExt( "spells_frost_damage" )
								+ ")" + "</font>";*/
					}
					break;
				case 'black_ball_aim':
					{
						text += "<br/>- " + GetLocStringByKeyExt( "spells_black_fire_projectile" );
						/*text += "<br/>" + fontDamage + "(" 
								+ GetLocStringByKeyExt( "spells_damages_damage" ) + ": " 
								+ GetLocStringByKeyExt( "spells_elemental_damage" )  + ", "
								+ GetLocStringByKeyExt( "spells_fire_damage" )
								+ ")" + "</font>";*/
					}
					break;
				case 'black_trap_aim':
					{
						text += "<br/>- " + GetLocStringByKeyExt( "spells_black_fire_trap" );
						/*text += "<br/>" + fontDamage + "(" 
								+ GetLocStringByKeyExt( "spells_damages_damage" ) + ": " 
								+ GetLocStringByKeyExt( "spells_direct_damage" )
								+ ")" + "</font>";*/
					}
					break;
				case 'energy_mine_aim':
					{
						text += "<br/>- " + GetLocStringByKeyExt( "spells_energy_mine" );
						/*text += "<br/>" + fontDamage + "(" 
								+ GetLocStringByKeyExt( "spells_damages_damage" ) + ": " 
								+ GetLocStringByKeyExt( "spells_shock_damage" )
								+ ")" + "</font>";*/
					}
					break;
				case 'gwin_ball_aim':
					{
						text += "<br/>- " + GetLocStringByKeyExt( "spells_sunspear" );
						/*text += "<br/>" + fontDamage + "(" 
								+ GetLocStringByKeyExt( "spells_damages_damage" ) + ": " 
								+ GetLocStringByKeyExt( "spells_shock_damage" )  + ", "
								+ GetLocStringByKeyExt( "spells_fire_damage" )
								+ ")" + "</font>";*/
					}
					break;
				case 'gwin_heavy_aim':
					{
						text += "<br/>- " + GetLocStringByKeyExt( "spells_gwin_heavy" );
						/*text += "<br/>" + fontDamage + "(" 
								+ GetLocStringByKeyExt( "spells_damages_damage" ) + ": " 
								+ GetLocStringByKeyExt( "spells_shock_damage" )
								+ ")" + "</font>";*/
					}
					break;
				case 'winter_mine_aim':
					{
						text += "<br/>- " + GetLocStringByKeyExt( "spells_winter_mine" );
						/*text += "<br/>" + fontDamage + "(" 
								+ GetLocStringByKeyExt( "spells_damages_damage" ) + ": " 
								+ GetLocStringByKeyExt( "spells_frost_damage" )
								+ ")" + "</font>";*/
					}
					break;
				case 'winter_heavy_aim':
					{
						text += "<br/>- " + GetLocStringByKeyExt( "spells_winter_heavy" );
						/*text += "<br/>" + fontDamage + "(" 
								+ GetLocStringByKeyExt( "spells_damages_damage" ) + ": " 
								+ GetLocStringByKeyExt( "spells_frost_damage" )
								+ ")" + "</font>";*/
					}
					break;
				case 'quileg_mine_aim':
					{
						text += "<br/>- " + GetLocStringByKeyExt( "spells_quileg_mine" );
						/*text += "<br/>" + fontDamage + "(" 
								+ GetLocStringByKeyExt( "spells_damages_damage" ) + ": " 
								+ GetLocStringByKeyExt( "spells_fire_damage" )
								+ ")" + "</font>";*/
					}
					break;
				case 'quileg_heavy_aim':
					{
						text += "<br/>- " + GetLocStringByKeyExt( "spells_quileg_heavy" );
						/*text += "<br/>" + fontDamage + "(" 
								+ GetLocStringByKeyExt( "spells_damages_damage" ) + ": " 
								+ GetLocStringByKeyExt( "spells_fire_damage" )
								+ ")" + "</font>";*/
					}
					break;
				case 'assassin_bolt_aim':
					{
						text += "<br/>- " + GetLocStringByKeyExt( "spells_assassin_bolt" );
						/*text += "<br/>" + fontDamage + "(" 
								+ GetLocStringByKeyExt( "spells_damages_damage" ) + ": " 
								+ GetLocStringByKeyExt( "spells_direct_damage" )
								+ ", " + GetLocStringByKeyExt( "spells_chance" ) + ": "
								+ GetLocStringByKeyExt( "effect_bleeding" ) + ", "
								+ GetLocStringByKeyExt( "attribute_name_poison" )
								+ ")" + "</font>";*/
					}
					break;
				case 'assassin_whirl_aim':
					{
						text += "<br/>- " + GetLocStringByKeyExt( "spells_assassin_whirl" );
						/*text += "<br/>" + fontDamage + "(" 
								+ GetLocStringByKeyExt( "spells_damages_damage" ) + ": " 
								+ GetLocStringByKeyExt( "spells_force_damage" )
								+ ")" + "</font>";*/
					}
					break;
				case 'vampire_fence_aim':
					{
						text += "<br/>- " + GetLocStringByKeyExt( "spells_vampire_fence" );
					}
					break;
				case 'valerie_stream':
					{
						text += "<br/>- " + GetLocStringByKeyExt( "spells_valerie_stream" );
					}
					break;
				case 'ulacile_thread':
					{
						text += "<br/>- " + GetLocStringByKeyExt( "spells_hook_spell" );
					}
					break;
				default:		
					break;
			}
		}
	}
	
	return text;
}