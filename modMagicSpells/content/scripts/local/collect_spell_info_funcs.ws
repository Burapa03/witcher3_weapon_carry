struct SpellsStringsSC
{
	var damage, elem_dmg, frost_dmg, poison_dmg, direct_dmg, shock_dmg, force_dmg, bleeding, poison, modifier, fire_dmg 			: string;
	var modifier_proj, modifier_trap, modifier_wave, modifier_stream, modifier_wavefar, modifier_trapspec, modifier_blast     	: string;
	var modifier_meteors, modifier_iceblast, modifier_meteors_quil, modifier_storm, damage_decrease, chance, burning, ret_text	: string;
	var fontItemName, fontDamage, modifier_shield, sword_attack																			: string;
};	

function initSpellsStringsSC() : SpellsStringsSC
{
	var str	: SpellsStringsSC;

	str.damage    					= GetLocStringByKeyExt( "spells_damages_damage" )   			;
	str.elem_dmg  					= GetLocStringByKeyExt( "spells_elemental_damage" ) 			;
	str.fire_dmg 					= GetLocStringByKeyExt( "spells_fire_damage" )      			;
	str.frost_dmg 					= GetLocStringByKeyExt( "spells_frost_damage" )     			;
	str.poison_dmg  				= GetLocStringByKeyExt( "spells_poison_damage" )    			;
	str.direct_dmg  				= GetLocStringByKeyExt( "spells_direct_damage" )    			;
	str.shock_dmg 					= GetLocStringByKeyExt( "spells_shock_damage" )     			;
	str.force_dmg 					= GetLocStringByKeyExt( "spells_force_damage" )				;
	str.bleeding					= GetLocStringByKeyExt( "effect_bleeding" )					;
	str.poison						= GetLocStringByKeyExt( "attribute_name_poison" )				;
	str.burning					= GetLocStringByKeyExt( "spells_burning_descr" )				;
	str.modifier					= GetLocStringByKeyExt( "spells_modifier" )					;	
	str.modifier_proj				= GetLocStringByKeyExt( "spells_modifier_projectile" )		;	
	str.modifier_trap				= GetLocStringByKeyExt( "spells_modifier_trap" )				;	
	str.modifier_wave				= GetLocStringByKeyExt( "spells_modifier_wave" )				;	
	str.modifier_stream			= GetLocStringByKeyExt( "spells_modifier_stream" )			;	
	str.modifier_wavefar			= GetLocStringByKeyExt( "spells_modifier_wave_far" )			;	
	str.modifier_trapspec			= GetLocStringByKeyExt( "spells_modifier_trap_spec" )			;	
	str.modifier_blast			= GetLocStringByKeyExt( "spells_modifier_blast" )				;	
	str.modifier_meteors			= GetLocStringByKeyExt( "spells_modifier_meteors" )			;	
	str.modifier_iceblast			= GetLocStringByKeyExt( "spells_modifier_iceblast" )			;	
	str.modifier_meteors_quil	= GetLocStringByKeyExt( "spells_modifier_meteors_quileg" )	;	
	str.modifier_storm			= GetLocStringByKeyExt( "spells_modifier_storm" )				;	
	str.damage_decrease    		= GetLocStringByKeyExt( "spells_less_damage" )   				;
	str.chance    					= GetLocStringByKeyExt( "spells_chance" )   					;
	str.modifier_shield			= GetLocStringByKeyExt( "spells_modifier_shield" )			;	
	str.sword_attack				= GetLocStringByKeyExt( "spells_modifier_sword_attack" )		;
	str.fontItemName 				= "<font size=\"21\" color=\"#034077\">"						;
	str.fontDamage 				= "<font size=\"17\">"											;
	
	return str;
}

function collect_spell_info_manualAiming( tier1 : bool, out result : bool, optional scrolling : bool ) : string	// NEXTGEN
{
	var i 													: int;
	var item_name_quick 									: name;
	var aiming_spells										: array<name>;
	
	var text												: string;
	var str												: SpellsStringsSC;

	str = GetMagicVigil().spellsStringStruct;

	check_ma_spells( scrolling );	// NEXTGEN
	aiming_spells = GetMagicVigil().manual_aim_spells;
	if ( aiming_spells.Size()>0 && tier1 )
	{
		result = true;
	
		//text += str.fontItemName + GetLocStringByKeyExt( "spells_manual_aiming_descr" ) + ":" + "</font>";
		text += "<font face=\"$BoldFont\">" + GetLocStringByKeyExt( "spells_manual_aiming_descr" ) +":" + "</font>";
						text += "<br/>   " + str.fontDamage
								+ GetLocStringByKeyExt( "spells_modifier_all" ) + ": "
								+ GetLocStringByKeyExt( "spells_manual_aiming_descr" )
								+ "." + "</font>";
		
		for( i=0; i<aiming_spells.Size(); i+=1 )
		{
			switch( aiming_spells[i] )
			{
				case 'stone_proj_aim':
					{
						text += "<br/>" + str.fontItemName + GetLocStringByKeyExt( "spells_stone_projectile" ) + "</font>";
						text += ". " + GetLocStringByKeyExt( "spells_one_target" ) + ".";
						text += "<br/>" + str.fontDamage + "" 
								+ str.damage + ": " 
								+ str.elem_dmg
								+ ".";
						text += "<br/>"
								+ str.modifier + ": "
								+ str.modifier_proj
								+ "." + "</font>";
					}
					break;
				case 'fire_granade_aim':
					{
						text += "<br/>" + str.fontItemName + GetLocStringByKeyExt( "spells_fireentity_projectile" ) + "</font>";
						text += ". " + GetLocStringByKeyExt( "spells_small_radius" ) + ".";
						text += "<br/>" + str.fontDamage + "" 
								+ str.damage + " " + str.damage_decrease + ": " 
								+ str.fire_dmg
								+ "."
								+ " " + str.chance + ": "
								+ str.burning
								+ ".";
						text += "<br/>"
								+ str.modifier + ": "
								+ str.modifier_proj
								+ "." + "</font>";
					}
					break;
				case 'ice_spear_aim':
					{
						text += "<br/>" + str.fontItemName + GetLocStringByKeyExt( "spells_iceentity_projectile" ) + "</font>";
						text += ". " + GetLocStringByKeyExt( "spells_one_target" ) + ".";
						text += "<br/>" + str.fontDamage + "" 
							+ str.damage + ": " 
							+ str.elem_dmg + ", "
							+ str.frost_dmg + ", "
							+ GetLocStringByKeyExt( "SlowdownEffect" )
							+ ".";
						text += "<br/>"
								+ str.modifier + ": "
								+ str.modifier_proj
								+ "." + "</font>";
					}
					break;
				case 'gnosis_fireball_aim':
					{
						text += "<br/>" + str.fontItemName + GetLocStringByKeyExt( "spells_fire_gnosis_fireball" ) + "</font>";
						text += ". " + GetLocStringByKeyExt( "spells_near_targets" ) + ".";
						text += "<br/>" + str.fontDamage + "" 
								+ str.damage + " " + str.damage_decrease + ": " 
								+ str.fire_dmg
								+ "."
								+ " " + str.chance + ": "
								+ str.burning
								+ ".";
						text += "<br/>"
								+ str.modifier + ": "
								+ str.modifier_proj
								+ "." + "</font>";
					}
					break;
				case 'gnosis_trap_aim':
					{
						text += "<br/>" + str.fontItemName + GetLocStringByKeyExt( "spells_fire_gnosis_trap" ) + "</font>";
						text += ". " + GetLocStringByKeyExt( "spells_fire_gnosis_trap_descr" ) + ".";
						text += "<br/>" + str.fontDamage + "" 
								+ str.damage + ": " 
								+ str.fire_dmg
								+ ".";
						text += "<br/>"
								+ str.modifier + ": "
								+ str.modifier_trap
								+ "." + "</font>";
					}
					break;
				case 'swamp_fireball_aim':
					{
						text += "<br/>" + str.fontItemName + GetLocStringByKeyExt( "spells_great_swamp_venom" ) + "</font>";
						text += ". " + GetLocStringByKeyExt( "spells_great_swamp_venom_descr" ) + ".";
						text += ". " + GetLocStringByKeyExt( "spells_one_target" );
						text += "<br/>" + str.fontDamage + "" 
								+ str.damage + ": " 
								+ str.poison_dmg + ", "
								+ str.poison
								+ ".";
						text += "<br/>"
								+ str.modifier + ": "
								+ str.modifier_proj
								+ "." + "</font>";
					}
					break;
				case 'swamp_trap_aim':
					{
						text += "<br/>" + str.fontItemName + GetLocStringByKeyExt( "spells_great_swamp_trap" ) + "</font>";
						text += ". " + GetLocStringByKeyExt( "spells_great_swamp_trap_descr" ) + ".";
						text += "<br/>" + str.fontDamage + "" 
								+ str.damage + ": " 
								+ str.poison_dmg + ", "
								+ str.fire_dmg
								+ ".";
						text += "<br/>"
								+ str.modifier + ": "
								+ str.modifier_trap
								+ "." + "</font>";
					}
					break;
				case 'frost_ball_aim':
					{
						text += "<br/>" + str.fontItemName + GetLocStringByKeyExt( "spells_permafrost_spear" ) + "</font>";
						text += ". " + GetLocStringByKeyExt( "spells_small_radius" ) + ".";
						text += "<br/>" + str.fontDamage + "" 
								+ str.damage + " " + str.damage_decrease + ": " 
								+ str.frost_dmg + ". "
								+ str.chance + ": "
								+ GetLocStringByKeyExt( "SlowdownEffect" )
								+ ".";
						text += "<br/>"
								+ str.modifier + ": "
								+ str.modifier_proj
								+ "." + "</font>";
					}
					break;
				case 'frost_trap_aim':
					{
						text += "<br/>" + str.fontItemName + GetLocStringByKeyExt( "spells_permafrost_trap" ) + "</font>";
						text += ". " + GetLocStringByKeyExt( "spells_permafrost_trap_descr" ) + ".";
						text += "<br/>" + str.fontDamage + "" 
								+ str.damage + ": " 
								+ str.frost_dmg
								+ ".";
						text += "<br/>"
								+ str.modifier + ": "
								+ str.modifier_trap
								+ "." + "</font>";
					}
					break;
				case 'black_ball_aim':
					{
						text += "<br/>" + str.fontItemName + GetLocStringByKeyExt( "spells_black_fire_projectile" ) + "</font>";
						text += ". " + GetLocStringByKeyExt( "spells_small_radius" ) + ".";
						text += "<br/>" + str.fontDamage + "" 
								+ str.damage + " " + str.damage_decrease + ": " 
								+ str.elem_dmg + ", "
								+ str.fire_dmg + ", "
								+ GetLocStringByKeyExt( "SlowdownEffect" )
								+ ".";
						text += "<br/>"
								+ str.modifier + ": "
								+ str.modifier_proj
								+ "." + "</font>";
					}
					break;
				case 'black_trap_aim':
					{
						text += "<br/>" + str.fontItemName + GetLocStringByKeyExt( "spells_black_fire_trap" ) + "</font>";
						text += ". " + GetLocStringByKeyExt( "spells_black_fire_trap_descr" ) + ".";
						text += "<br/>" + str.fontDamage + "" 
								+ str.damage + ": " 
								+ str.elem_dmg + ", "
								+ str.fire_dmg + ", "
								+ str.direct_dmg
								+ ".";
						text += "<br/>"
								+ str.modifier + ": "
								+ str.modifier_trap
								+ "." + "</font>";
					}
					break;
				case 'energy_mine_aim':
					{
						text += "<br/>" + str.fontItemName + GetLocStringByKeyExt( "spells_energy_mine" ) + "</font>";
						text += ". " + GetLocStringByKeyExt( "spells_small_radius" ) + ".";
						text += "<br/>" + str.fontDamage + "" 
								+ str.damage + " " + str.damage_decrease + ": " 
								+ str.shock_dmg + ", "
								+ GetLocStringByKeyExt( "effect_confusion" )
								+ ".";
						text += "<br/>"
								+ str.modifier + ": "
								+ str.modifier_proj
								+ "." + "</font>";
					}
					break;
				case 'gwin_ball_aim':
					{
						text += "<br/>" + str.fontItemName + GetLocStringByKeyExt( "spells_sunspear" ) + "</font>";
						text += ". " + GetLocStringByKeyExt( "spells_small_radius" ) + ".";
						text += "<br/>" + str.fontDamage + "" 
								+ str.damage + " " + str.damage_decrease + ": " 
								+ str.shock_dmg + ", "
								+ str.fire_dmg
								+ ".";
						text += "<br/>"
								+ str.modifier + ": "
								+ str.modifier_proj
								+ "." + "</font>";
					}
					break;
				case 'gwin_heavy_aim':
					{
						text += "<br/>" + str.fontItemName + GetLocStringByKeyExt( "spells_gwin_heavy" ) + "</font>";
						text += ". " + GetLocStringByKeyExt( "spells_pierce_target" ) + ".";
						text += "<br/>" + str.fontDamage + "" 
								+ str.damage + " " + str.damage_decrease + ": "
								+ str.shock_dmg
								+ ".";
						text += "<br/>"
								+ str.modifier + ": "
								+ str.modifier_proj
								+ "." + "</font>";
					}
					break;
				case 'winter_mine_aim':
					{
						text += "<br/>" + str.fontItemName + GetLocStringByKeyExt( "spells_winter_mine" ) + "</font>";
						text += ". " + GetLocStringByKeyExt( "spells_small_radius" ) + ".";
						text += "<br/>" + str.fontDamage + "" 
								+ str.damage + " " + str.damage_decrease + ": " 
								+ str.frost_dmg + ". "
								+ str.chance + ": "
								+ GetLocStringByKeyExt( "spells_frozen_descr" )
								+ ".";
						text += "<br/>"
								+ str.modifier + ": "
								+ str.modifier_proj
								+ "." + "</font>";
					}
					break;
				case 'winter_heavy_aim':
					{
						text += "<br/>" + str.fontItemName + GetLocStringByKeyExt( "spells_winter_heavy" ) + "</font>";
						text += ". " + GetLocStringByKeyExt( "spells_pierce_target" ) + ".";
						text += "<br/>" + str.fontDamage + "" 
								+ str.damage + " " + str.damage_decrease + ": "
								+ str.frost_dmg
								+ "."
								+ " " + str.chance + ": "
								+ GetLocStringByKeyExt( "spells_frozen_descr" )
								+ ".";
						text += "<br/>"
								+ str.modifier + ": "
								+ str.modifier_proj
								+ "." + "</font>";
					}
					break;
				case 'quileg_mine_aim':
					{
						text += "<br/>" + str.fontItemName + GetLocStringByKeyExt( "spells_quileg_mine" ) + "</font>";
						text += ". " + GetLocStringByKeyExt( "spells_small_radius" ) + ".";
						text += "<br/>" + str.fontDamage + "" 
								+ str.damage + " " + str.damage_decrease + ": " 
								+ str.fire_dmg + ", "
								+ GetLocStringByKeyExt( "spells_knockdown_descr" )
								+ ".";
						text += "<br/>"
								+ str.modifier + ": "
								+ str.modifier_proj
								+ "." + "</font>";
					}
					break;
				case 'quileg_heavy_aim':
					{
						text += "<br/>" + str.fontItemName + GetLocStringByKeyExt( "spells_quileg_heavy" ) + "</font>";
						text += ". " + GetLocStringByKeyExt( "spells_pierce_target" ) + ".";
						text += "<br/>" + str.fontDamage + "" 
								+ str.damage + ": " 
								+ str.fire_dmg
								+ "."
								+ " " + str.chance + ": "
								+ str.burning
								+ ".";
						text += "<br/>"
								+ str.modifier + ": "
								+ str.modifier_proj
								+ "." + "</font>";
					}
					break;
				case 'assassin_bolt_aim':
					{
						text += "<br/>" + str.fontItemName + GetLocStringByKeyExt( "spells_assassin_bolt" ) + "</font>";
						text += ". " + GetLocStringByKeyExt( "spells_assassin_bolt_descr" );
						text += ". " + GetLocStringByKeyExt( "spells_pierce_target" ) + ".";
						text += "<br/>" + str.fontDamage + "" 
								+ str.damage + ": " 
								+ str.direct_dmg
								+ "."
								+ " " + str.chance + ": "
								+ GetLocStringByKeyExt( "effect_bleeding" ) + ", "
								+ GetLocStringByKeyExt( "attribute_name_poison" )
								+ "." + "</font>";
					}
					break;
				case 'assassin_whirl_aim':
					{
						text += "<br/>" + str.fontItemName + GetLocStringByKeyExt( "spells_assassin_whirl" ) + "</font>";
						text += ". " + GetLocStringByKeyExt( "spells_pierce_target" ) + ".";
						//text += "<br/>" + str.fontDamage + "   " 
						text += "<br/>" + str.fontDamage + "" 
								+ str.damage + " " + str.damage_decrease + ": "
								+ str.force_dmg
								+ "."
								+ " " + str.chance + ": "
								+ GetLocStringByKeyExt( "spells_knockdown_descr" )
								+ ".";
						text += "<br/>"
						//text += "<br/>   "
								+ str.modifier + ": "
								+ str.modifier_proj
								+ "." + "</font>";
					}
					break;
				case 'vampire_fence_aim':
					{
						text += "<br/>" + str.fontItemName + GetLocStringByKeyExt( "spells_vampire_fence" ) + "</font>";
						text += ". " + GetLocStringByKeyExt( "spells_vampire_fence_descr" ) + ".";
					}
					break;
				case 'valerie_stream':
					{
						text += "<br/>" + str.fontItemName + GetLocStringByKeyExt( "spells_valerie_stream" ) + "</font>";
						text += ". " + GetLocStringByKeyExt( "spells_valerie_stream_descr" ) + ".";
					}
					break;
				case 'ulacile_thread':
					{
						text += "<br/>" + str.fontItemName + GetLocStringByKeyExt( "spells_hook_spell" ) + "</font>";
						text += ". " + GetLocStringByKeyExt( "spells_hook_spell_descr_ma" ) + ".";
					}
					break;
				default:		
					break;
			}
		}
	}
	
	return text;
}

function collect_spell_info_addCombat( slot : string ) : string
{
	var str												: SpellsStringsSC;
	var text												: string;

	str = GetMagicVigil().spellsStringStruct;

	if ( GetMagicAddCombat().active )
	{
		if ( GetMagicAddCombat().GetCurrentStateName() == 'Magic_AdditionalCombat_Spear' )
		{
			if ( slot == "Yrden" )
			{
				text += str.fontItemName + GetLocStringByKeyExt( "spells_theta_weapon_sp_yrden" ) + "</font>";
				text += "<br/>" + GetLocStringByKeyExt( "spells_theta_weapon_sp_yrden_descr" ) + ".";
				text += "<br/>" + str.fontDamage + "" 
						+ str.damage + ": " 
						+ str.shock_dmg + ", "
						+ str.fire_dmg
						+ "."
						+ " " + str.chance + ": "
						+ str.burning
						+ ".";
				text += "<br/>"
						+ str.modifier + ": "
						+ str.modifier_wave
						+ "." + "</font>";
				text += "<br/>" + "<br/>";
			}
			else
			if ( slot == "Quen" )
			{
				text += str.fontItemName + GetLocStringByKeyExt( "spells_theta_weapon_sp_quen" ) + "</font>";
				text += "<br/>" + GetLocStringByKeyExt( "spells_theta_weapon_sp_quen_descr" ) + ".";
				text += "<br/>" + str.fontDamage + "" 
						+ str.damage + ": " 
						+ str.elem_dmg + ", "
						+ str.fire_dmg
						+ ".";
				text += "<br/>"
						+ str.modifier + ": "
						+ str.modifier_proj
						+ "." + "</font>";
				text += "<br/>" + "<br/>";
			}
			else
			if ( slot == "Igni" )
			{
				text += str.fontItemName + GetLocStringByKeyExt( "spells_theta_weapon_sp_igni" ) + "</font>";
				text += "<br/>" + GetLocStringByKeyExt( "spells_theta_weapon_sp_igni_descr" ) + ".";
				text += "<br/>" + str.fontDamage + "" 
						+ str.damage + ": " 
						+ str.elem_dmg + ", "
						+ str.fire_dmg + ", "
						+ GetLocStringByKeyExt( "SlowdownEffect" )
						+ ".";
				text += "<br/>"
						+ str.modifier + ": "
						+ str.modifier_wavefar
						+ "." + "</font>";
				text += "<br/>" + "<br/>";
			}
			else
			if ( slot == "Axii" )
			{
				text += str.fontItemName + GetLocStringByKeyExt( "spells_theta_weapon_sp_axii" ) + "</font>";
				text += "<br/>" + GetLocStringByKeyExt( "spells_theta_weapon_sp_axii_descr" ) + ".";
				text += "<br/>" + str.fontDamage + "" 
						+ GetLocStringByKeyExt( "spells_addcombat_sworddmg" ) + " (" + "+50% " + str.direct_dmg + ")"
						+ "."
						+ "</font>";
				text += "<br/>" + "<br/>";
			}
			else
			if ( slot == "Aard" )
			{
				text += str.fontItemName + GetLocStringByKeyExt( "spells_theta_weapon_sp_aard" ) + "</font>";
				text += "<br/>" + GetLocStringByKeyExt( "spells_theta_weapon_sp_aard_descr" ) + ".";
				text += "<br/>" + str.fontDamage + "" 
						+ GetLocStringByKeyExt( "spells_addcombat_sworddmg" )
						+ "."
						+ "</font>";
				text += "<br/>" + "<br/>";
			}
		}
	}
	
	return text;
}

function collect_spell_info_spiritualBlade( slot : string ) : string
{
	var str								: SpellsStringsSC;
	var text								: string;

	str = GetMagicVigil().spellsStringStruct;
	
	if ( SPGetSpiritualBlade().active )
	{
		if ( slot == "Yrden" )
		{
			text += str.fontItemName + GetLocStringByKeyExt( "spells_spiritual_blade_sp_yrden" ) + "</font>";
			text += "<br/>" + GetLocStringByKeyExt( "spells_spiritual_blade_sp_yrden_descr" ) + ".";
			text += "<br/>" + str.fontDamage + "" 
					+ str.damage + ": " 
					+ GetLocStringByKeyExt( "spells_assassin_chain_sword_d" ) 
					+ " - " + GetLocStringByKeyExt( "spells_spiritual_blade_strong_attack" ) 
					+ " (300%)"
					//+ ", "
					//+ GetLocStringByKeyExt( "spells_knockdown_descr" )
					+ ".";
			text += "</font>";
			text += "<br/>" + "<br/>";
		}
		else
		if ( slot == "Quen" )
		{
			text += str.fontItemName + GetLocStringByKeyExt( "spells_spiritual_blade_sp_quen" ) + "</font>";
			text += "<br/>" + GetLocStringByKeyExt( "spells_spiritual_blade_sp_quen_descr" ) + ".";
			text += "<br/>" + str.fontDamage + "" 
					+ str.damage + ": " 
					+ GetLocStringByKeyExt( "spells_assassin_chain_sword_d" ) 
					+ " - " + GetLocStringByKeyExt( "spells_spiritual_blade_fast_attack" ) 
					+ " (200%)"
					+ ", "
					+ GetLocStringByKeyExt( "SlowdownEffect" )
					+ ".";
			text += "</font>";
			text += "<br/>" + "<br/>";
		}
		else
		if ( slot == "Igni" )
		{
			text += str.fontItemName + GetLocStringByKeyExt( "spells_spiritual_blade_sp_igni" ) + "</font>";
			text += "<br/>" + GetLocStringByKeyExt( "spells_spiritual_blade_sp_igni_descr" ) + ".";
			text += "<br/>" + str.fontDamage + "" 
					+ str.damage + ": " 
					+ GetLocStringByKeyExt( "spells_assassin_chain_sword_d" ) 
					+ " - " + GetLocStringByKeyExt( "spells_spiritual_blade_strong_attack" ) 
					+ " (100%)"
					+ "."
					+ " " + str.chance + ": "
					+ str.bleeding
					+ ".";
			text += "</font>";
			text += "<br/>" + "<br/>";
		}
		else
		if ( slot == "Axii" )
		{
			text += str.fontItemName + GetLocStringByKeyExt( "spells_spiritual_blade_sp_axii" ) + "</font>";
			text += "<br/>" + GetLocStringByKeyExt( "spells_spiritual_blade_sp_axii_descr" ) + ".";
			text += "<br/>" + str.fontDamage + "" 
					+ str.damage + ": " 
					+ GetLocStringByKeyExt( "spells_assassin_chain_sword_d" ) 
					+ " - " + GetLocStringByKeyExt( "spells_spiritual_blade_strong_attack" ) 
					+ " (500%)"
					+ "."
					+ " " + str.chance + ": "
					+ GetLocStringByKeyExt( "spells_knockdown_descr" )
					+ ".";
			text += "</font>";
			text += "<br/>" + "<br/>";
		}
		else
		if ( slot == "Aard" )
		{
			text += str.fontItemName + GetLocStringByKeyExt( "spells_spiritual_blade_sp_aard" ) + "</font>";
			text += "<br/>" + GetLocStringByKeyExt( "spells_spiritual_blade_sp_aard_descr" ) + ".";
			text += "<br/>" + str.fontDamage + "" 
					+ str.damage + ": " 
					+ GetLocStringByKeyExt( "spells_assassin_chain_sword_d" ) 
					+ " - " + GetLocStringByKeyExt( "spells_spiritual_blade_fast_attack" ) 
					+ " (100%)"
					+ ".";
			text += "</font>";
			text += "<br/>" + "<br/>";
		}
	}
	
	return text;
}

function collect_spell_info_ardat( slot : string ) : string
{
	var str								: SpellsStringsSC;
	var text								: string;

	str = GetMagicVigil().spellsStringStruct;
	
	if ( GetArdatBow().ardat_bow_active )
	{
		if ( slot == "Yrden" )
		{
			text += str.fontItemName + GetLocStringByKeyExt( "ardat_bow_yrden_arrows" ) + "</font>";
			text += "<br/>" + GetLocStringByKeyExt( "ardat_bow_yrden_arrows_descr" ) + ".";
			text += "<br/>" + str.fontDamage + "" 
					+ str.damage + ": " + str.direct_dmg + ", " + str.elem_dmg
					+ ".";
			text += "<br/>"
					+ str.modifier + " (" + GetLocStringByKeyExt( "ardat_bow_vacuum_blast" ) + ")" + ": "
					+ str.modifier_wave
					+ "." + "</font>";
			text += "<br/>" + "<br/>";
		}
		else
		if ( slot == "Quen" )
		{
			text += str.fontItemName + GetLocStringByKeyExt( "ardat_bow_quen_arrows" ) + "</font>";
			text += "<br/>" + GetLocStringByKeyExt( "ardat_bow_quen_arrows_descr" ) + ".";
			text += "<br/>" + str.fontDamage + "" 
					+ str.damage + ": " + str.shock_dmg + ", " + str.elem_dmg + ".";
			text += "</font>";
			text += "<br/>" + "<br/>";
		}
		else
		if ( slot == "Igni" )
		{
			text += str.fontItemName + GetLocStringByKeyExt( "ardat_bow_igni_arrows" ) + "</font>";
			text += "<br/>" + GetLocStringByKeyExt( "ardat_bow_igni_arrows_descr" ) + ".";
			text += "<br/>" + str.fontDamage + "" 
					+ str.damage + ": " + str.fire_dmg + ", " + GetLocStringByKeyExt( "ardat_bow_piercing" ) 
					+ ".";
			text += "<br/>"
					+ str.modifier + " (" + GetLocStringByKeyExt( "spells_quileg_mine" ) + ")" + ": "
					+ str.modifier_proj
					+ "." + "</font>";
			text += "<br/>" + "<br/>";
		}
		else
		if ( slot == "Axii" )
		{
			text += str.fontItemName + GetLocStringByKeyExt( "ardat_bow_axii_arrows" ) + "</font>";
			text += "<br/>" + GetLocStringByKeyExt( "ardat_bow_axii_arrows_descr" ) + ".";
			text += "<br/>" + str.fontDamage + "" 
					+ str.damage + ": " + GetLocStringByKeyExt( "ardat_bow_slashing" ) + ", " + GetLocStringByKeyExt( "ardat_bow_piercing" ) + ".";
			text += "</font>";
			text += "<br/>" + "<br/>";
		}
		else
		if ( slot == "Aard" )
		{
			text += str.fontItemName + GetLocStringByKeyExt( "ardat_bow_aard_arrows" ) + "</font>";
			text += "<br/>" + GetLocStringByKeyExt( "ardat_bow_aard_arrows_descr" ) + ".";
			text += "<br/>" + str.fontDamage + "" 
					+ str.damage + ": " + GetLocStringByKeyExt( "ardat_bow_slashing" ) + ", " + GetLocStringByKeyExt( "ardat_bow_piercing" ) + ".";
			text += "</font>";
			text += "<br/>" + "<br/>";
		}
	}
	
	return text;
}

function collect_spell_info_archonChain( slot : string ) : string
{
	var str								: SpellsStringsSC;
	var text								: string;
	
	str = GetMagicVigil().spellsStringStruct;

	if ( GetAssassinChain()
		&& !GetMagicVigil().is_inside_energy 
		&& !GetMagicVigil().is_inside_veil
		&& is_holding_sword_spells()
		&& thePlayer.GetCurrentStateName() != 'CombatFists'
		&& !thePlayer.HasBuff( EET_LukatielSword )
		)
	{
		if ( slot == "Yrden" )
		{
			text += str.fontItemName + GetLocStringByKeyExt( "spells_assassin_chain_yrden_n" ) + "</font>";
			text += "<br/>" + GetLocStringByKeyExt( "spells_assassin_chain_yrden_d" ) + ".";
			text += "<br/>" + str.fontDamage + "" 
					+ str.damage + ": " 
					+ GetLocStringByKeyExt( "spells_assassin_chain_sword_d" ) + " (50%)"
					+ ", "
					+ str.direct_dmg + " (50%)" + ".";
			text += "</font>";
			text += "<br/>" + "<br/>";
		}
		else
		if ( slot == "Quen" )
		{
			text += str.fontItemName + GetLocStringByKeyExt( "spells_assassin_chain_quen_n" ) + "</font>";
			text += "<br/>" + GetLocStringByKeyExt( "spells_assassin_chain_quen_d" ) + ".";
			text += "<br/>" + str.fontDamage + "" 
					+ str.damage + ": " 
					+ GetLocStringByKeyExt( "spells_assassin_chain_sword_d" ) + " (50%)"
					+ ", "
					+ str.shock_dmg + " (50%)"
					+ "."
					+ " " + str.chance + ": "
					+ GetLocStringByKeyExt( "effect_confusion" )
					+ "." + "</font>";
			text += "<br/>" + "<br/>";
		}
		else
		if ( slot == "Igni" )
		{
			text += str.fontItemName + GetLocStringByKeyExt( "spells_assassin_chain_igni_n" ) + "</font>";
			text += "<br/>" + GetLocStringByKeyExt( "spells_assassin_chain_igni_d" ) + ".";
			text += "<br/>" + str.fontDamage + "" 
					+ str.damage + ": " 
					+ GetLocStringByKeyExt( "spells_assassin_chain_sword_d" ) + " (50%)"
					+ ", "
					+ str.fire_dmg + " (50%)"
					+ "."
					+ " " + str.chance + ": "
					+ str.burning
					+ "." + "</font>";
			text += "<br/>" + "<br/>";
		}
		else
		if ( slot == "Axii" )
		{
			text += str.fontItemName + GetLocStringByKeyExt( "spells_assassin_chain_axii_n" ) + "</font>";
			text += "<br/>" + GetLocStringByKeyExt( "spells_assassin_chain_axii_d" ) + ".";
			text += "<br/>" + str.fontDamage + "" 
					+ str.damage + ": " 
					+ GetLocStringByKeyExt( "spells_assassin_chain_sword_d" ) + " (50%)"
					+ ", "
					+ str.frost_dmg + " (50%)"
					+ "."
					+ " " + str.chance + ": "
					+ GetLocStringByKeyExt( "SlowdownEffect" )
					+ "." + "</font>";
			text += "<br/>" + "<br/>";
		}
		else
		if ( slot == "Aard" )
		{
			text += str.fontItemName + GetLocStringByKeyExt( "spells_assassin_chain_aard_n" ) + "</font>";
			text += "<br/>" + GetLocStringByKeyExt( "spells_assassin_chain_aard_d" ) + ".";
			text += "<br/>" + str.fontDamage + "" 
					+ str.damage + ": " 
					+ GetLocStringByKeyExt( "spells_assassin_chain_sword_d" ) + " (100%)"
					+ "."
					+ " " + str.chance + ": "
					+ str.bleeding
					+ "." + "</font>";
			text += "<br/>" + "<br/>";
		}
	}
		
	return text;
}


function collect_spell_info_by_item_BlackFire( spellname : name, out text : string )
{
	var str								: SpellsStringsSC;

	str = GetMagicVigil().spellsStringStruct;

	if ( spellname == 'black_fire_trap' )
		{
			text += str.fontItemName + GetLocStringByKeyExt( "spells_black_fire_trap" ) + "</font>";
			text += "<br/>" + GetLocStringByKeyExt( "spells_black_fire_trap_descr" ) + ".";
			text += "<br/>" + str.fontDamage + "" 
					+ str.damage + ": " 
					+ str.elem_dmg + ", "
					+ str.fire_dmg + ", "
					+ str.direct_dmg
					+ ".";
			text += "<br/>"
					+ str.modifier + ": "
					+ str.modifier_trap
					+ "." + "</font>";
		}
	else if ( spellname == 'black_fire_shield' )
		{
			text += str.fontItemName + GetLocStringByKeyExt( "spells_black_fire_shield" ) + "</font>";
			text += "<br/>" + GetLocStringByKeyExt( "spells_black_fire_shield_descr" ) + ".";
			text += "<br/>" + str.fontDamage + "" 
					+ str.damage + ": " 
					+ str.elem_dmg + ", "
					+ str.fire_dmg
					+ ".";
			text += "<br/>"
					+ str.modifier + ": "
					+ str.modifier_shield
					+ "." + "</font>";
		}
	else if ( spellname == 'black_fire_stream' )
		{
			text += str.fontItemName + GetLocStringByKeyExt( "spells_black_fire_stream" ) + "</font>";
			text += "<br/>" + GetLocStringByKeyExt( "spells_black_fire_stream_descr" ) + ".";
			text += "<br/>" + str.fontDamage + "" 
					+ str.damage + ": " 
					+ str.elem_dmg + ", "
					+ str.fire_dmg + ", "
					+ GetLocStringByKeyExt( "SlowdownEffect" )
					+ ".";
			text += "<br/>"
					+ str.modifier + ": "
					+ str.modifier_stream
					+ "." + "</font>";
		}
	else if ( spellname == 'black_fire_projectile' )
		{
			text += str.fontItemName + GetLocStringByKeyExt( "spells_black_fire_projectile" ) + "</font>";
			text += "<br/>" + GetLocStringByKeyExt( "spells_black_fire_projectile_descr" ) + ".";
			text += "<br/>" + GetLocStringByKeyExt( "spells_small_radius" ) + ".";
			text += "<br/>" + str.fontDamage + "" 
					+ str.damage + " " + str.damage_decrease + ": " 
					+ str.elem_dmg + ", "
					+ str.fire_dmg + ", "
					+ GetLocStringByKeyExt( "SlowdownEffect" )
					+ ".";
			text += "<br/>"
					+ str.modifier + ": "
					+ str.modifier_proj
					+ "." + "</font>";
		}
	else if ( spellname == 'black_fire_cone' )
		{
			text += str.fontItemName + GetLocStringByKeyExt( "spells_black_fire_cone" ) + "</font>";
			text += "<br/>" + GetLocStringByKeyExt( "spells_black_fire_cone_descr" ) + ".";
			text += "<br/>" + str.fontDamage + "" 
					+ str.damage + ": " 
					+ str.elem_dmg + ", "
					+ str.fire_dmg + ", "
					+ GetLocStringByKeyExt( "SlowdownEffect" )
					+ ".";
			text += "<br/>"
					+ str.modifier + ": "
					+ str.modifier_wave
					+ "." + "</font>";
		}
}

function collect_spell_info_by_item_FireGnosis( spellname : name, out text : string )
{
	var str								: SpellsStringsSC;

	str = GetMagicVigil().spellsStringStruct;
	
	if ( spellname == 'fire_gnosis_trap' )
		{
			text += str.fontItemName + GetLocStringByKeyExt( "spells_fire_gnosis_trap" ) + "</font>";
			text += "<br/>" + GetLocStringByKeyExt( "spells_fire_gnosis_trap_descr" ) + ".";
			text += "<br/>" + str.fontDamage + "" 
					+ str.damage + ": " 
					+ str.fire_dmg
					+ ".";
			text += "<br/>"
					+ str.modifier + ": "
					+ str.modifier_trap
					+ "." + "</font>";
		}
	else if ( spellname == 'fire_gnosis_stream' )
		{
			text += str.fontItemName + GetLocStringByKeyExt( "spells_fire_gnosis_stream" ) + "</font>";
			text += "<br/>" + GetLocStringByKeyExt( "spells_fire_gnosis_stream_descr" ) + ".";
			text += "<br/>" + str.fontDamage + "" 
					+ str.damage + ": " 
					+ str.fire_dmg
					+ "."
					+ "<br/>" + str.chance + ": "
					+ str.burning
					+ ".";
			text += "<br/>"
					+ str.modifier + ": "
					+ str.modifier_stream
					+ "." + "</font>";
		}
	else if ( spellname == 'fire_gnosis_fireball' )
		{
			text += str.fontItemName + GetLocStringByKeyExt( "spells_fire_gnosis_fireball" ) + "</font>";
			text += "<br/>" + GetLocStringByKeyExt( "spells_fire_gnosis_fireball_descr" ) + ".";
			text += "<br/>" + GetLocStringByKeyExt( "spells_near_targets" ) + ".";
			text += "<br/>" + str.fontDamage + "" 
					+ str.damage + " " + str.damage_decrease + ": " 
					+ str.fire_dmg
					+ "."
					+ "<br/>" + str.chance + ": "
					+ str.burning
					+ ".";
			text += "<br/>"
					+ str.modifier + ": "
					+ str.modifier_proj
					+ "." + "</font>";
		}
	else if ( spellname == 'fireflies' )
		{
			text += str.fontItemName + GetLocStringByKeyExt( "spells_fire_gnosis_fireflies" ) + "</font>";
			text += "<br/>" + GetLocStringByKeyExt( "spells_fire_gnosis_fireflies_descr" ) + ".";
			//text += "<br/>" + GetLocStringByKeyExt( "spells_near_targets" ) + ".";
			if ( SPGetWinterBlade_1() )
			{
				text += "<br/>" + str.fontDamage + "" 
					+ str.damage + ": " 
					+ str.frost_dmg
					+ "."
					+ "<br/>" + str.chance + ": "
					+ GetLocStringByKeyExt( "SlowdownEffect" )
					+ ".";
			}
			else
			if ( SPGetPoisonBlade_1() )
			{
				text += "<br/>" + str.fontDamage + "" 
					+ str.damage + ": " 
					+ str.poison_dmg
					+ "."
					+ "<br/>" + str.chance + ": "
					+ str.poison
					+ ".";
			}
			else
			if ( SPGetUlacileBlade_1() )
			{
				text += "<br/>" + str.fontDamage + "" 
					+ str.damage + ": " 
					+ str.shock_dmg
					+ ".";
			}
			else
			if ( SPGetIceBlade_1() )
			{
				text += "<br/>" + str.fontDamage + "" 
					+ str.damage + ": " 
					+ str.elem_dmg + ", "
					+ str.frost_dmg
					+ "."
					+ "<br/>" + str.chance + ": "
					+ GetLocStringByKeyExt( "SlowdownEffect" )
					+ ".";
			}
			else
			{
				text += "<br/>" + str.fontDamage + "" 
					+ str.damage + ": " 
					+ str.fire_dmg
					+ "."
					+ "<br/>" + str.chance + ": "
					+ str.burning
					+ ".";
			}
			text += "<br/>"
					+ str.modifier + ": "
					+ str.modifier_proj
					+ "." + "</font>";
		}
	else if ( spellname == 'fire_gnosis_cone' )
		{
			text += str.fontItemName + GetLocStringByKeyExt( "spells_fire_gnosis_cone" ) + "</font>";
			text += "<br/>" + GetLocStringByKeyExt( "spells_fire_gnosis_cone_descr" ) + ".";
			text += "<br/>" + str.fontDamage + "" 
					+ str.damage + ": " 
					+ str.fire_dmg
					+ "."
					+ "<br/>" + str.chance + ": "
					+ str.burning
					+ ".";
			text += "<br/>"
					+ str.modifier + ": "
					+ str.modifier_wavefar
					+ "." + "</font>";
		}
}

function collect_spell_info_by_item_Permafrost( spellname : name, out text : string )
{
	var str								: SpellsStringsSC;

	str = GetMagicVigil().spellsStringStruct;

	if ( spellname == 'permafrost_trap' )
		{
			text += str.fontItemName + GetLocStringByKeyExt( "spells_permafrost_trap" ) + "</font>";
			text += "<br/>" + GetLocStringByKeyExt( "spells_permafrost_trap_descr" ) + ".";
			text += "<br/>" + str.fontDamage + "" 
					+ str.damage + ": " 
					+ str.frost_dmg
					+ ".";
			text += "<br/>"
					+ str.modifier + ": "
					+ str.modifier_trap
					+ "." + "</font>";
		}
	else if ( spellname == 'hybernation' )
		{
			text += str.fontItemName + GetLocStringByKeyExt( "spells_permafrost_hybernation" ) + "</font>";
			text += "<br/>" + GetLocStringByKeyExt( "spells_permafrost_hybernation_descr" ) + ".";
		}
	else if ( spellname == 'permafrost_stream' )
		{
			text += str.fontItemName + GetLocStringByKeyExt( "spells_permafrost_stream_spell" ) + "</font>";
			text += "<br/>" + GetLocStringByKeyExt( "spells_permafrost_stream_spell_descr" ) + ".";
			text += "<br/>" + str.fontDamage + "" 
					+ str.damage + ": " 
					+ str.frost_dmg + ", "
					+ GetLocStringByKeyExt( "SlowdownEffect" ) + ", "
					+ GetLocStringByKeyExt( "spells_frozen_descr" )
					+ ".";
			text += "<br/>"
					+ str.modifier + ": "
					+ str.modifier_stream
					+ "." + "</font>";
		}
	else if ( spellname == 'permafrost_spear' )
		{
			text += str.fontItemName + GetLocStringByKeyExt( "spells_permafrost_spear" ) + "</font>";
			text += "<br/>" + GetLocStringByKeyExt( "spells_permafrost_spear_descr" ) + ".";
			text += "<br/>" + GetLocStringByKeyExt( "spells_small_radius" ) + ".";
			text += "<br/>" + str.fontDamage + "" 
					+ str.damage + " " + str.damage_decrease + ": " 
					+ str.frost_dmg + ".<br/>"
					+ str.chance + ": "
					+ GetLocStringByKeyExt( "SlowdownEffect" )
					+ ".";
			text += "<br/>"
					+ str.modifier + ": "
					+ str.modifier_proj
					+ "." + "</font>";
		}
	else if ( spellname == 'permafrost_cone' )
		{
			text += str.fontItemName + GetLocStringByKeyExt( "spells_permafrost_cone" ) + "</font>";
			text += "<br/>" + GetLocStringByKeyExt( "spells_permafrost_cone_descr" ) + ".";
			text += "<br/>" + str.fontDamage + "" 
					+ str.damage + ": " 
					+ str.frost_dmg + ".<br/>"
					+ str.chance + ": "
					+ GetLocStringByKeyExt( "SlowdownEffect" )
					+ ".";
			text += "<br/>"
					+ str.modifier + ": "
					+ str.modifier_wavefar
					+ "." + "</font>";
		}
}

function collect_spell_info_by_item_StoneEntity( spellname : name, out text : string )
{
	var str								: SpellsStringsSC;

	str = GetMagicVigil().spellsStringStruct;

	if ( spellname == 'stone_golem' )
		{
			text += str.fontItemName + GetLocStringByKeyExt( "spells_stone_golem" ) + "</font>";
			text += "<br/>" + GetLocStringByKeyExt( "spells_stone_golem_descr" ) + ".";
		}
	else if ( spellname == 'stone_line' )
		{
			text += str.fontItemName + GetLocStringByKeyExt( "spells_stone_line" ) + "</font>";
			text += "<br/>" + GetLocStringByKeyExt( "spells_stone_line_descr" ) + ".";
			text += "<br/>" + str.fontDamage + "" 
					+ str.damage + ": " 
					+ str.elem_dmg + ", "
					+ GetLocStringByKeyExt( "spells_knockdown_descr" )
					+ ".";
			text += "<br/>"
					+ str.modifier + ": "
					+ str.modifier_wavefar
					+ "." + "</font>";
		}
	else if ( spellname == 'stone_projectile' )
		{
			text += str.fontItemName + GetLocStringByKeyExt( "spells_stone_projectile" ) + "</font>";
			text += "<br/>" + GetLocStringByKeyExt( "spells_stone_projectile_descr_new" ) + ".";
			//text += "<br/>" + GetLocStringByKeyExt( "spells_one_target" ) + ".";
			text += "<br/>" + str.fontDamage + "" 
					+ str.damage + ": " 
					+ str.elem_dmg
					+ ".";
			text += "<br/>"
					+ str.modifier + ": "
					+ str.modifier_proj
					+ "." + "</font>";
		}
	else if ( spellname == 'stone_area' )
		{
			text += str.fontItemName + GetLocStringByKeyExt( "spells_stone_area" ) + "</font>";
			text += "<br/>" + GetLocStringByKeyExt( "spells_stone_area_descr" ) + ".";
			text += "<br/>" + str.fontDamage + "" 
					+ str.damage + ": " 
					+ str.elem_dmg
					+ ".<br/>"
					+ str.chance + ": "
					+ GetLocStringByKeyExt( "spells_knockdown_descr" )
					+ ".";
			text += "<br/>"
					+ str.modifier + ": "
					+ str.modifier_wavefar
					+ "." + "</font>";
		}
}

function collect_spell_info_by_item_IceEntity( spellname : name, out text : string )
{
	var str								: SpellsStringsSC;

	str = GetMagicVigil().spellsStringStruct;

	if ( spellname == 'ice_golem' )
		{
			text += str.fontItemName + GetLocStringByKeyExt( "spells_ice_golem" ) + "</font>";
			text += "<br/>" + GetLocStringByKeyExt( "spells_ice_golem_descr" ) + ".";
		}
	else if ( spellname == 'ice_line' )
		{
			text += str.fontItemName + GetLocStringByKeyExt( "spells_ice_line" ) + "</font>";
			text += "<br/>" + GetLocStringByKeyExt( "spells_ice_line_descr" ) + ".";
			text += "<br/>" + str.fontDamage + "" 
					+ str.damage + ": " 
					+ str.elem_dmg + ", "
					+ str.frost_dmg + ", "
					+ GetLocStringByKeyExt( "spells_knockdown_descr" )
					+ ".";
			text += "<br/>"
					+ str.modifier + ": "
					+ str.modifier_wavefar
					+ "." + "</font>";
		}
	else if ( spellname == 'iceentity_projectile' )
		{
			text += str.fontItemName + GetLocStringByKeyExt( "spells_iceentity_projectile" ) + "</font>";
			text += "<br/>" + GetLocStringByKeyExt( "spells_iceentity_projectile_descr_new" ) + ".";
			//text += "<br/>" + GetLocStringByKeyExt( "spells_pierce_target" ) + ".";
			text += "<br/>" + str.fontDamage + "" 
					+ str.damage + ": " 
					+ str.elem_dmg + ", "
					+ str.frost_dmg + ", "
					+ GetLocStringByKeyExt( "SlowdownEffect" )
					+ ".";
			text += "<br/>"
					+ str.modifier + ": "
					+ str.modifier_proj
					+ "." + "</font>";
		}
	else if ( spellname == 'ice_area' )
		{
			text += str.fontItemName + GetLocStringByKeyExt( "spells_ice_area" ) + "</font>";
			text += "<br/>" + GetLocStringByKeyExt( "spells_ice_area_descr" ) + ".";
			text += "<br/>" + str.fontDamage + "" 
					+ str.damage + ": " 
					+ str.frost_dmg
					+ ".<br/>"
					+ str.chance + ": "
					+ GetLocStringByKeyExt( "spells_frozen_descr" )
					+ ".";
			text += "<br/>"
					+ str.modifier + ": "
					+ str.modifier_wavefar
					+ "." + "</font>";
		}
}

function collect_spell_info_by_item_FireEntity( spellname : name, out text : string )
{
	var str								: SpellsStringsSC;

	str = GetMagicVigil().spellsStringStruct;

	if ( spellname == 'fire_golem' )
		{
			text += str.fontItemName + GetLocStringByKeyExt( "spells_fire_golem" ) + "</font>";
			text += "<br/>" + GetLocStringByKeyExt( "spells_fire_golem_descr" ) + ".";
		}
	else if ( spellname == 'fire_line' )
		{
			text += str.fontItemName + GetLocStringByKeyExt( "spells_fire_line" ) + "</font>";
			text += "<br/>" + GetLocStringByKeyExt( "spells_fire_line_descr" ) + ".";
			text += "<br/>" + str.fontDamage + "" 
					+ str.damage + ": " 
					+ str.fire_dmg
					+ "."
					+ "<br/>" + str.chance + ": "
					+ str.burning
					+ ".";
			text += "<br/>"
					+ str.modifier + ": "
					+ str.modifier_wavefar
					+ "." + "</font>";
		}
	else if ( spellname == 'fireentity_projectile' )
		{
			text += str.fontItemName + GetLocStringByKeyExt( "spells_fireentity_projectile" ) + "</font>";
			text += "<br/>" + GetLocStringByKeyExt( "spells_fireentity_projectile_descr" ) + ".";
			text += "<br/>" + GetLocStringByKeyExt( "spells_small_radius" ) + ".";
			text += "<br/>" + str.fontDamage + "" 
					+ str.damage + " " + str.damage_decrease + ": " 
					+ str.fire_dmg
					+ "."
					+ "<br/>" + str.chance + ": "
					+ str.burning
					+ ".";
			text += "<br/>"
					+ str.modifier + ": "
					+ str.modifier_proj
					+ "." + "</font>";
		}
	else if ( spellname == 'fire_area' )
		{
			text += str.fontItemName + GetLocStringByKeyExt( "spells_fire_area" ) + "</font>";
			text += "<br/>" + GetLocStringByKeyExt( "spells_fire_area_descr" ) + ".";
			text += "<br/>" + str.fontDamage + "" 
					+ str.damage + ": " 
					+ str.fire_dmg
					+ "."
					+ "<br/>" + str.chance + ": "
					+ str.burning
					+ ".";
			text += "<br/>"
					+ str.modifier + ": "
					+ str.modifier_wavefar
					+ "." + "</font>";
		}
}

function collect_spell_info_by_item_GreatSwamp( spellname : name, out text : string )
{
	var str								: SpellsStringsSC;

	str = GetMagicVigil().spellsStringStruct;

	if ( spellname == 'great_swamp_trap' )
		{
			text += str.fontItemName + GetLocStringByKeyExt( "spells_great_swamp_trap" ) + "</font>";
			text += "<br/>" + GetLocStringByKeyExt( "spells_great_swamp_trap_descr" ) + ".";
			text += "<br/>" + str.fontDamage + "" 
					+ str.damage + ": " 
					+ str.poison_dmg + ", "
					+ str.fire_dmg
					+ ".";
			text += "<br/>"
					+ str.modifier + ": "
					+ str.modifier_trap
					+ "." + "</font>";
		}
		
	else if ( spellname == 'poison_blade' )
		{
			text += str.fontItemName + GetLocStringByKeyExt( "spells_great_swamp_blade" ) + "</font>";
			text += "<br/>" + GetLocStringByKeyExt( "spells_great_swamp_blade_descr" ) + ".";
			text += "<br/>" + str.fontDamage + "" 
					+ str.damage + ": " 
					+ str.poison_dmg + " (30%)"
					+ "."
					+ " " + str.chance + ": "
					+ str.poison
					+ ".";
			text += "<br/>"
					+ str.modifier + ": "
					+ GetLocStringByKeyExt( "spells_modifier_sword" )
					+ "." + "</font>";
		}
		
	else if ( spellname == 'great_swamp_stream' )
		{
			text += str.fontItemName + GetLocStringByKeyExt( "spells_great_swamp_stream" ) + "</font>";
			text += "<br/>" + GetLocStringByKeyExt( "spells_great_swamp_stream_descr" ) + ".";
			text += "<br/>" + str.fontDamage + "" 
					+ str.damage + ": " 
					+ str.poison_dmg + ", "
					+ str.fire_dmg + ", "
					+ GetLocStringByKeyExt( "SlowdownEffect" )
					+ "."
					+ "<br/>" + str.chance + ": "
					+ str.poison
					+ ".";
			text += "<br/>"
					+ str.modifier + ": "
					+ str.modifier_stream
					+ "." + "</font>";
		}
	else if ( spellname == 'great_swamp_venom' )
		{
			text += str.fontItemName + GetLocStringByKeyExt( "spells_great_swamp_venom" ) + "</font>";
			text += "<br/>" + GetLocStringByKeyExt( "spells_great_swamp_venom_descr" ) + ".";
			text += "<br/>" + GetLocStringByKeyExt( "spells_one_target" ) + ".";
			text += "<br/>" + str.fontDamage + "" 
					+ str.damage + ": " 
					+ str.poison_dmg + ", "
					+ str.poison
					+ ".";
			text += "<br/>"
					+ str.modifier + ": "
					+ str.modifier_proj
					+ "." + "</font>";
		}
	else if ( spellname == 'great_swamp_cone' )
		{
			text += str.fontItemName + GetLocStringByKeyExt( "spells_great_swamp_cone" ) + "</font>";
			text += "<br/>" + GetLocStringByKeyExt( "spells_great_swamp_cone_descr" ) + ".";
			text += "<br/>" + str.fontDamage + "" 
					+ str.damage + ": " 
					+ str.poison_dmg + ", "
					+ str.fire_dmg
					+ "."
					+ "<br/>" + str.chance + ": "
					+ str.poison
					+ ".";
			text += "<br/>"
					+ str.modifier + ": "
					+ str.modifier_wavefar
					+ "." + "</font>";
		}
}

function collect_spell_info_by_item_Energy( spellname : name, out text : string )
{
	var str								: SpellsStringsSC;

	str = GetMagicVigil().spellsStringStruct;

	if ( spellname == 'energy_circle' )
		{
			text += str.fontItemName + GetLocStringByKeyExt( "spells_energy_circle" ) + "</font>";
			text += "<br/>" + GetLocStringByKeyExt( "spells_energy_circle_descr" ) + ".";
			text += "<br/>" + str.fontDamage + ""
					+ str.modifier + ": "
					+ str.sword_attack
					+ "." + "</font>";
		}
	else if ( spellname == 'energy_shield' )
		{
			text += str.fontItemName + GetLocStringByKeyExt( "spells_energy_shield" ) + "</font>";
			text += "<br/>" + GetLocStringByKeyExt( "spells_energy_shield_descr" ) + ".";
			text += "<br/>" + str.fontDamage + "" 
					+ str.damage + ": " 
					+ str.shock_dmg
					+ ".";
			text += "<br/>"
					+ str.modifier + ": "
					+ str.modifier_shield
					+ "." + "</font>";
		}
	else if ( spellname == 'energy_stream' )
		{
			text += str.fontItemName + GetLocStringByKeyExt( "spells_energy_stream" ) + "</font>";
			text += "<br/>" + GetLocStringByKeyExt( "spells_energy_stream_descr" ) + ".";
			text += "<br/>" + str.fontDamage + "" 
					+ str.damage + ": " 
					+ str.shock_dmg + ", "
					+ GetLocStringByKeyExt( "SlowdownEffect" )
					+ ".";
			text += "<br/>"
					+ str.modifier + ": "
					+ str.modifier_stream
					+ "." + "</font>";
		}
	else if ( spellname == 'energy_lightning' )
		{
			text += str.fontItemName + GetLocStringByKeyExt( "spells_energy_lightning" ) + "</font>";
			text += "<br/>" + GetLocStringByKeyExt( "spells_energy_lightning_descr" ) + ".";
			text += "<br/>" + GetLocStringByKeyExt( "spells_one_target" ) + ".";
			text += "<br/>" + str.fontDamage + "" 
					+ str.damage + ": " 
					+ str.shock_dmg
					+ ".";
			text += "<br/>"
					+ str.modifier + ": "
					+ str.modifier_proj
					+ "." + "</font>";
		}
	else if ( spellname == 'energy_cone' )
		{
			text += str.fontItemName + GetLocStringByKeyExt( "spells_energy_cone" ) + "</font>";
			text += "<br/>" + GetLocStringByKeyExt( "spells_energy_cone_descr" ) + ".";
			text += "<br/>" + str.fontDamage + "" 
					+ str.damage + ": " 
					+ str.shock_dmg
					+ ".";
			text += "<br/>"
					+ str.modifier + ": "
					+ str.modifier_wavefar
					+ "." + "</font>";
		}
}

function collect_spell_info_by_item_ForestWitch( spellname : name, out text : string )
{
	var str								: SpellsStringsSC;

	str = GetMagicVigil().spellsStringStruct;

	if ( spellname == 'black_panther' )
		{
			text += str.fontItemName + GetLocStringByKeyExt( "spells_black_panther" ) + "</font>";
			text += "<br/>" + GetLocStringByKeyExt( "spells_black_panther_descr" ) + ".";
		}
	else if ( spellname == 'witch_root' )
		{
			text += str.fontItemName + GetLocStringByKeyExt( "spells_witch_root" ) + "</font>";
			text += "<br/>" + GetLocStringByKeyExt( "spells_witch_root_descr" ) + ".";
			text += "<br/>" + GetLocStringByKeyExt( "spells_small_radius" ) + ".";
			text += "<br/>" + GetLocStringByKeyExt( "spells_damage_to_player" ) + ".";
			text += "<br/>" + str.fontDamage + "" 
					+ str.damage + " " + str.damage_decrease + ": " 
					+ str.elem_dmg
					+ "."
					+ "<br/>" + str.chance + ": "
					+ str.bleeding
					+ ".";
			text += "<br/>"
					+ str.modifier + ": "
					+ str.modifier_proj
					+ "." + "</font>";
		}
	else if ( spellname == 'rootstrain' )
		{
			text += str.fontItemName + GetLocStringByKeyExt( "spells_rootstrain" ) + "</font>";
			text += "<br/>" + GetLocStringByKeyExt( "spells_rootstrain_descr" ) + ".";
		}
}

function collect_spell_info_by_item_Beauty( spellname : name, out text : string )
{
	var str								: SpellsStringsSC;

	str = GetMagicVigil().spellsStringStruct;

	if ( spellname == 'arena_of_dancers' )
		{
			text += str.fontItemName + GetLocStringByKeyExt( "spells_arena_of_dancers" ) + "</font>";
			text += "<br/>" + GetLocStringByKeyExt( "spells_arena_of_dancers_descr" ) + ".";
		}
	else if ( spellname == 'death_from_behind' )
		{
			text += str.fontItemName + GetLocStringByKeyExt( "spells_death_from_behind" ) + "</font>";
			text += "<br/>" + GetLocStringByKeyExt( "spells_death_from_behind_descr" ) + ".";
		}
	else if ( spellname == 'moon_dagger' )
		{
			text += str.fontItemName + GetLocStringByKeyExt( "spells_moon_dagger_spell" ) + "</font>";
			text += "<br/>" + GetLocStringByKeyExt( "spells_moon_dagger_spell_descr" ) + ".";
			text += "<br/>" + GetLocStringByKeyExt( "spells_one_target" ) + ".";
			text += "<br/>" + str.fontDamage + "" 
					+ str.damage + ": " 
					+ str.elem_dmg + ", "
					+ str.bleeding + "/"
					+ str.poison
					+ ".";
			text += "<br/>"
					+ str.modifier + ": "
					+ str.modifier_proj
					+ "." + "</font>";
		}
	else if ( spellname == 'sand_pillars' )
		{
			text += str.fontItemName + GetLocStringByKeyExt( "spells_sand_pillars_spell" ) + "</font>";
			text += "<br/>" + GetLocStringByKeyExt( "spells_sand_pillars_spell_descr" ) + ".";
			text += "<br/>" + GetLocStringByKeyExt( "spells_around_targets" ) + ".";
			text += "<br/>" + str.fontDamage + "" 
					+ str.damage + ": "  
					+ str.elem_dmg + " (" + "+50% " + str.direct_dmg + ")" + ", "
					+ GetLocStringByKeyExt( "spells_knockdown_descr" )
					+ ".";
			text += "<br/>"
					+ str.modifier + ": "
					+ str.modifier_blast
					+ "." + "</font>";
		}
	else if ( spellname == 'ardat_bow' )
		{
			text += str.fontItemName + GetLocStringByKeyExt( "spells_ardat_bow" ) + "</font>";
			text += "<br/>" + GetLocStringByKeyExt( "spells_ardat_bow_descr2" ) + ".";
		}
}

function collect_spell_info_by_item_GraveWarden( spellname : name, out text : string )
{
	var str								: SpellsStringsSC;

	str = GetMagicVigil().spellsStringStruct;

	if ( spellname == 'torn_veil' )
		{
			text += str.fontItemName + GetLocStringByKeyExt( "spells_torn_veil" ) + "</font>";
			text += "<br/>" + GetLocStringByKeyExt( "spells_torn_veil_descr" ) + ".";
			text += "<br/>" + str.fontDamage + "" 
					+ str.modifier + ": "
					+ str.sword_attack
					+ "." + "</font>";
		}
	else if ( spellname == 'abyss_watcher' )
		{
			text += str.fontItemName + GetLocStringByKeyExt( "spells_abyss_watcher" ) + "</font>";
			text += "<br/>" + GetLocStringByKeyExt( "spells_abyss_watcher_descr" ) + ".";
		}
	else if ( spellname == 'exile' )
		{
			text += str.fontItemName + GetLocStringByKeyExt( "spells_exile_spell" ) + "</font>";
			text += "<br/>" + GetLocStringByKeyExt( "spells_exile_spell_descr" ) + ".";
			text += "<br/>" + str.fontDamage + "" 
					+ str.damage + ": " 
					+ str.direct_dmg
					+ "." + "</font>";
		}
	else if ( spellname == 'grave_flame' )
		{
			text += str.fontItemName + GetLocStringByKeyExt( "spells_grave_flame" ) + "</font>";
			text += "<br/>" + GetLocStringByKeyExt( "spells_grave_flame_descr" ) + ".";
			text += "<br/>" + str.fontDamage + "" 
					+ str.damage + ": " 
					+ str.fire_dmg + ", "
					+ str.poison_dmg + ", "
					+ str.elem_dmg
					+ "."
					+ "<br/>" + str.chance + ": "
					+ str.burning + ", "
					+ str.poison + ", "
					+ GetLocStringByKeyExt( "SlowdownEffect" )
					+ ".";
			text += "<br/>"
					+ str.modifier + ": "
					+ str.modifier_wave
					+ "." + "</font>";
		}
}

function collect_spell_info_by_item_Transference( spellname : name, out text : string )
{
	var str								: SpellsStringsSC;

	str = GetMagicVigil().spellsStringStruct;

	if ( spellname == 'transference_spell' )
		{
			text += str.fontItemName + GetLocStringByKeyExt( "spells_transference_spell" ) + "</font>";
			text += "<br/>" + GetLocStringByKeyExt( "spells_transference_spell_descr" ) + ".";
		}
	else if ( spellname == 'space_distort_spell' )
		{
			text += str.fontItemName + GetLocStringByKeyExt( "spells_space_distort_spell" ) + "</font>";
			text += "<br/>" + GetLocStringByKeyExt( "spells_space_distort_spell_descr" ) + ".";
		}
	else if ( spellname == 'death_harbinger' )
		{
			text += str.fontItemName + GetLocStringByKeyExt( "spells_death_harbinger" ) + "</font>";
			text += "<br/>" + GetLocStringByKeyExt( "spells_death_harbinger_descr" ) + ".";
		}
		
	else if ( spellname == 'theta_weapon' )
		{
			text += str.fontItemName + GetLocStringByKeyExt( "spells_theta_weapon_spell" ) + "</font>";
			text += "<br/>" + GetLocStringByKeyExt( "spells_theta_weapon_spell_descr" ) + ".";
		}
		
	else if ( spellname == 'teleportation_spell' )
		{
			text += str.fontItemName + GetLocStringByKeyExt( "spells_teleportation_spell" ) + "</font>";
			text += "<br/>" + GetLocStringByKeyExt( "spells_teleportation_spell_descr" ) + ".";
		}
}

function collect_spell_info_by_item_Carrying( spellname : name, out text : string )
{
	var str								: SpellsStringsSC;

	str = GetMagicVigil().spellsStringStruct;

	if ( spellname == 'carry_spell' )
		{
			text += str.fontItemName + GetLocStringByKeyExt( "spells_carry_spell" ) + "</font>";
			text += "<br/>" + GetLocStringByKeyExt( "spells_carry_spell_descr" ) + ".";
		}
	else if ( spellname == 'light_source_spell' )
		{
			text += str.fontItemName + GetLocStringByKeyExt( "spells_light_source_spell" ) + "</font>";
			text += "<br/>" + GetLocStringByKeyExt( "spells_light_source_spell_descr" ) + ".";
			
			text += "<br/>" + "<font face=\"$BoldFont\">" + GetLocStringByKeyExt( "ControlLayout_Focus" ) + "</font>";
			text += GetLocStringByKeyExt( "spells_light_source_spell_descr_add2" ) + ".";
			
			text += "<br/>" + GetLocStringByKeyExt( "spells_custombook_tooltip_change_press" ) + " ";
			text += "<font face=\"$BoldFont\">" + GetLocStringByKeyExt( "camera_lock" ) + "</font>";
			text += GetLocStringByKeyExt( "spells_light_source_spell_descr_add" ) + ".";
		}
		
	else if ( spellname == 'spells_seeker' )
		{
			text += str.fontItemName + GetLocStringByKeyExt( "spells_seeker_spell" ) + "</font>";
			text += "<br/>" + GetLocStringByKeyExt( "spells_seeker_spell_descr" ) + ".";
		}
	else if ( spellname == 'void_book_spell' )
		{
			text += str.fontItemName + GetLocStringByKeyExt( "spells_void_book_spell" ) + "</font>";
			text += "<br/>" + GetLocStringByKeyExt( "spells_void_book_spell_descr" ) + ".";
		}
}

function collect_spell_info_by_item_WinterSouls( spellname : name, out text : string )
{
	var str								: SpellsStringsSC;

	str = GetMagicVigil().spellsStringStruct;

	if ( spellname == 'winter_souls_tornado' )
		{
			text += str.fontItemName + GetLocStringByKeyExt( "spells_winter_souls_tornado" ) + "</font>";
			text += "<br/>" + GetLocStringByKeyExt( "spells_winter_souls_tornado_descr" ) + ".";
			text += "<br/>" + str.fontDamage + "" 
					+ str.damage + ": " 
					+ str.frost_dmg
					+ ".";
			text += "<br/>"
					+ str.modifier + ": "
					+ str.modifier_trapspec
					+ "." + "</font>";
		}
	else if ( spellname == 'winter_souls_shield' )
		{
			text += str.fontItemName + GetLocStringByKeyExt( "spells_winter_souls_shield" ) + "</font>";
			text += "<br/>" + GetLocStringByKeyExt( "spells_winter_souls_shield_descr" ) + ".";
			text += "<br/>" + str.fontDamage + "" 
					+ str.damage + ": " 
					+ str.frost_dmg
					+ ".<br/>"
					+ str.chance + ": "
					+ GetLocStringByKeyExt( "spells_frozen_descr" )
					+ ".";
			text += "<br/>"
					+ str.modifier + ": "
					+ str.modifier_shield
					+ "." + "</font>";
		}
	else if ( spellname == 'winter_souls_stream' )
		{
			text += str.fontItemName + GetLocStringByKeyExt( "spells_winter_souls_stream" ) + "</font>";
			text += "<br/>" + GetLocStringByKeyExt( "spells_winter_souls_stream_descr" ) + ".";
			text += "<br/>" + str.fontDamage + "" 
					+ str.damage + ": " 
					+ str.frost_dmg + ", "
					+ GetLocStringByKeyExt( "SlowdownEffect" )
					+ "."
					+ "<br/>" + str.chance + ": "
					+ GetLocStringByKeyExt( "spells_frozen_descr" )
					+ ".";
			text += "<br/>"
					+ str.modifier + ": "
					+ str.modifier_stream
					+ "." + "</font>";
		}
	else if ( spellname == 'winter_souls_cone' )
		{
			text += str.fontItemName + GetLocStringByKeyExt( "spells_winter_souls_cone" ) + "</font>";
			text += "<br/>" + GetLocStringByKeyExt( "spells_winter_souls_cone_descr" ) + ".";
			text += "<br/>" + str.fontDamage + "" 
					+ str.damage + ": " 
					+ str.frost_dmg + ", "
					+ GetLocStringByKeyExt( "SlowdownEffect" )
					+ ".";
			text += "<br/>"
					+ str.modifier + ": "
					+ str.modifier_wave
					+ "." + "</font>";
		}
	else if ( spellname == 'winter_souls_blast' )
		{
			text += str.fontItemName + GetLocStringByKeyExt( "spells_winter_souls_blast" ) + "</font>";
			text += "<br/>" + GetLocStringByKeyExt( "spells_winter_souls_blast_descr" ) + ".";
			text += "<br/>" + GetLocStringByKeyExt( "spells_around_targets" ) + ".";
			text += "<br/>" + str.fontDamage + "" 
					+ str.damage + ": " 
					+ str.frost_dmg + ", "
					+ GetLocStringByKeyExt( "SlowdownEffect" )
					+ "."
					+ "<br/>" + str.chance + ": "
					+ GetLocStringByKeyExt( "spells_frozen_descr" )
					+ ".";
			text += "<br/>"
					+ str.modifier + ": "
					+ str.modifier_blast
					+ "." + "</font>";
		}
}

function collect_spell_info_by_item_MeteorFire( spellname : name, out text : string )
{
	var str								: SpellsStringsSC;

	str = GetMagicVigil().spellsStringStruct;

	if ( spellname == 'meteor_fire' )
		{
			text += str.fontItemName + GetLocStringByKeyExt( "spells_meteor_fire" ) + "</font>";
			text += "<br/>" + GetLocStringByKeyExt( "spells_meteor_fire_descr" ) + ".";
			text += "<br/>" + GetLocStringByKeyExt( "spells_small_radius" ) + ".";
			text += "<br/>" + str.fontDamage + "" 
					+ str.damage + ": " 
					+ str.fire_dmg
					+ "."
					+ "<br/>" + str.chance + ": "
					+ str.burning
					+ ".";
			text += "<br/>"
					+ str.modifier + ": "
					+ str.modifier_meteors
					+ "." + "</font>";
		}
	else if ( spellname == 'flame_of_dawn' )
		{
			text += str.fontItemName + GetLocStringByKeyExt( "spells_meteor_fire_blade" ) + "</font>";
			text += "<br/>" + GetLocStringByKeyExt( "spells_meteor_fire_blade_descr" ) + ".";
			text += "<br/>" + str.fontDamage + "" 
					+ str.damage + ": " 
					+ str.fire_dmg + " (30%)"
					+ "."
					+ " " + str.chance + ": "
					+ str.burning
					+ ".";
			text += "<br/>"
					+ str.modifier + ": "
					+ GetLocStringByKeyExt( "spells_modifier_sword" )
					+ "." + "</font>";
					
			text += "<br/>" + GetLocStringByKeyExt( "spells_swords_buff_rend_add" )
					+ ".";
			text += "<br/>" + str.fontDamage
					+ GetLocStringByKeyExt( "spells_addcombat_sworddmg_heavy" )
					+ " " + GetLocStringByKeyExt( "spells_sword_rend_damage" )
					+ ": " + str.fire_dmg
					+ "."
					+ " " + str.chance + ": "
					+ str.burning
					+ "." + "</font>";
		}
}

function collect_spell_info_by_item_MeteorFrost( spellname : name, out text : string )
{
	var str								: SpellsStringsSC;

	str = GetMagicVigil().spellsStringStruct;

	if ( spellname == 'meteor_frost' )
		{
			text += str.fontItemName + GetLocStringByKeyExt( "spells_meteor_frost" ) + "</font>";
			text += "<br/>" + GetLocStringByKeyExt( "spells_meteor_frost_descr" ) + ".";
			text += "<br/>" + GetLocStringByKeyExt( "spells_small_radius" ) + ".";
			text += "<br/>" + str.fontDamage + "" 
					+ str.damage + ": " 
					+ str.frost_dmg + ", "
					+ GetLocStringByKeyExt( "SlowdownEffect" )
					+ "."
					+ "<br/>" + str.chance + ": "
					+ GetLocStringByKeyExt( "spells_frozen_descr" )
					+ ".";
			text += "<br/>"
					+ str.modifier + ": "
					+ str.modifier_meteors
					+ "." + "</font>";
		}
	else if ( spellname == 'blade_of_winter' )
		{
			text += str.fontItemName + GetLocStringByKeyExt( "spells_meteor_frost_blade" ) + "</font>";
			text += "<br/>" + GetLocStringByKeyExt( "spells_meteor_frost_blade_descr" ) + ".";
			text += "<br/>" + str.fontDamage + "" 
					+ str.damage + ": " 
					+ str.frost_dmg + " (30%)"
					+ "."
					+ " " + str.chance + ": "
					+ GetLocStringByKeyExt( "SlowdownEffect" )
					+ ".";
			text += "<br/>"
					+ str.modifier + ": "
					+ GetLocStringByKeyExt( "spells_modifier_sword" )
					+ "." + "</font>";
					
			text += "<br/>" + GetLocStringByKeyExt( "spells_swords_buff_rend_add" )
					+ ".";
			text += "<br/>" + str.fontDamage
					+ GetLocStringByKeyExt( "spells_addcombat_sworddmg_heavy" )
					+ " " + GetLocStringByKeyExt( "spells_sword_rend_damage" )
					+ ": " + str.frost_dmg
					+ "."
					+ " " + str.chance + ": "
					+ GetLocStringByKeyExt( "spells_frozen_descr" )
					+ "." + "</font>";
		}
}

function collect_spell_info_by_item_WhiteSphere( spellname : name, out text : string )
{
	var str								: SpellsStringsSC;

	str = GetMagicVigil().spellsStringStruct;

	if ( spellname == 'iceblast' )
		{
			text += str.fontItemName + GetLocStringByKeyExt( "spells_iceblast" ) + "</font>";
			text += "<br/>" + GetLocStringByKeyExt( "spells_iceblast_descr" ) + ".";
			text += "<br/>" + GetLocStringByKeyExt( "spells_small_radius" ) + ".";
			text += "<br/>" + str.fontDamage + "" 
					+ str.damage + ": " 
					+ str.frost_dmg + ", "
					+ GetLocStringByKeyExt( "SlowdownEffect" )
					+ "."
					+ "<br/>" + str.chance + ": "
					+ GetLocStringByKeyExt( "spells_frozen_descr" )
					+ ".";
			text += "<br/>"
					+ str.modifier + ": "
					+ str.modifier_iceblast
					+ "." + "</font>";
		}
	else if ( spellname == 'ice_blade' )
		{
			text += str.fontItemName + GetLocStringByKeyExt( "spells_iceblast_blade" ) + "</font>";
			text += "<br/>" + GetLocStringByKeyExt( "spells_iceblast_blade_descr" ) + ".";
			text += "<br/>" + str.fontDamage + "" 
					+ str.damage + ": " 
					+ str.frost_dmg + " (10%)"
					+ ", " + str.direct_dmg + " (40%)"
					+ ".";
			text += "<br/>"
					+ str.modifier + ": "
					+ GetLocStringByKeyExt( "spells_modifier_sword" )
					+ "." + "</font>";
					
			text += "<br/>" + GetLocStringByKeyExt( "spells_swords_buff_rend_add" )
					+ ".";
			text += "<br/>" + str.fontDamage
					+ GetLocStringByKeyExt( "spells_addcombat_sworddmg_heavy" )
					+ " " + GetLocStringByKeyExt( "spells_sword_rend_damage" )
					+ ": " + str.elem_dmg
					+ "."
					+ " " + str.chance + ": "
					+ GetLocStringByKeyExt( "spells_knockdown_descr" )
					+ "." + "</font>";
		}

}

function collect_spell_info_by_item_Quileg( spellname : name, out text : string )
{
	var str								: SpellsStringsSC;

	str = GetMagicVigil().spellsStringStruct;

	if ( spellname == 'fire_vortex' )
		{
			text += str.fontItemName + GetLocStringByKeyExt( "spells_fire_vortex" ) + "</font>";
			text += "<br/>" + GetLocStringByKeyExt( "spells_fire_vortex_descr" ) + ".";
			text += "<br/>" + str.fontDamage + "" 
					+ str.damage + ": " 
					+ str.fire_dmg
					+ ".";
			text += "<br/>"
					+ str.modifier + ": "
					+ str.modifier_trapspec
					+ "." + "</font>";
		}
	else if ( spellname == 'quileg_shield' )
		{
			text += str.fontItemName + GetLocStringByKeyExt( "spells_quileg_shield" ) + "</font>";
			text += "<br/>" + GetLocStringByKeyExt( "spells_quileg_shield_descr" ) + ".";
			text += "<br/>" + str.fontDamage + "" 
					+ str.damage + ": " 
					+ str.fire_dmg
					+ ".";
			text += "<br/>"
					+ str.modifier + ": "
					+ str.modifier_shield
					+ "." + "</font>";
		}
	else if ( spellname == 'quileg_stream' )
		{
			text += str.fontItemName + GetLocStringByKeyExt( "spells_quileg_stream" ) + "</font>";
			text += "<br/>" + GetLocStringByKeyExt( "spells_quileg_stream_descr" ) + ".";
			text += "<br/>" + str.fontDamage + "" 
					+ str.damage + ": " 
					+ str.fire_dmg + ", "
					+ str.burning
					+ ".";
			text += "<br/>"
					+ str.modifier + ": "
					+ str.modifier_stream
					+ "." + "</font>";
		}
	else if ( spellname == 'quileg_meteors' )
		{
			text += str.fontItemName + GetLocStringByKeyExt( "spells_quileg_meteors" ) + "</font>";
			text += "<br/>" + GetLocStringByKeyExt( "spells_quileg_meteors_descr" ) + ".";
			text += "<br/>" + str.fontDamage + "" 
					+ str.damage + ": " 
					+ str.fire_dmg
					+ "."
					+ "<br/>" + str.chance + ": "
					+ str.burning
					+ ".";
			text += "<br/>"
					+ str.modifier + ": "
					+ str.modifier_meteors_quil
					+ "." + "</font>";
		}
	else if ( spellname == 'quileg_blast' )
		{
			text += str.fontItemName + GetLocStringByKeyExt( "spells_quileg_blast" ) + "</font>";
			text += "<br/>" + GetLocStringByKeyExt( "spells_quileg_blast_descr" ) + ".";
			text += "<br/>" + GetLocStringByKeyExt( "spells_around_targets" ) + ".";
			text += "<br/>" + str.fontDamage + "" 
					+ str.damage + ": " 
					+ str.fire_dmg
					+ "."
					+ "<br/>" + str.chance + ": "
					+ str.burning
					+ ".";
			text += "<br/>"
					+ str.modifier + ": "
					+ str.modifier_blast
					+ "." + "</font>";
		}
}

function collect_spell_info_by_item_BloodMoon( spellname : name, out text : string )
{
	var str								: SpellsStringsSC;

	str = GetMagicVigil().spellsStringStruct;

	if ( spellname == 'blood_moon_trap' )
		{
			text += str.fontItemName + GetLocStringByKeyExt( "spells_blood_moon_trap" ) + "</font>";
			text += "<br/>" + GetLocStringByKeyExt( "spells_blood_moon_trap_descr" ) + ".";
			text += "<br/>" + str.fontDamage + "" 
					+ str.damage + ": " 
					+ str.direct_dmg
					+ ".";
			text += "<br/>"
					+ str.modifier + ": "
					+ str.modifier_trapspec
					+ "." + "</font>";
		}
	else if ( spellname == 'pure_existence' )
		{
			text += str.fontItemName + GetLocStringByKeyExt( "spells_pure_existence" ) + "</font>";
			text += "<br/>" + GetLocStringByKeyExt( "spells_pure_existence_descr" ) + ".";
		}
	else if ( spellname == 'valerie_stream' )
		{
			text += str.fontItemName + GetLocStringByKeyExt( "spells_valerie_stream" ) + "</font>";
			text += "<br/>" + GetLocStringByKeyExt( "spells_valerie_stream_descr" ) + ".";
			text += "<br/>" + str.fontDamage + "" 
					+ str.damage + ": " 
					+ str.direct_dmg
					+ "."
					+ "<br/>" + str.chance + ": "
					+ GetLocStringByKeyExt( "SlowdownEffect" )
					+ ".";
			text += "<br/>"
					+ str.modifier + ": "
					+ str.modifier_stream
					+ "." + "</font>";
		}
	else if ( spellname == 'vampiric_flame' )
		{
			text += str.fontItemName + GetLocStringByKeyExt( "spells_vampiric_flame_blade" ) + "</font>";
			text += "<br/>" + GetLocStringByKeyExt( "spells_vampiric_flame_blade_descr" ) + ".";
			text += "<br/>" + str.fontDamage + "" 
					+ str.damage + ": " 
					+ str.fire_dmg + " (5%)"
					+ ","
					+ " " + str.bleeding
					+ ".";
			text += "<br/>"
					+ str.modifier + ": "
					+ GetLocStringByKeyExt( "spells_modifier_sword" )
					+ "." + "</font>";
					
			text += "<br/>" + GetLocStringByKeyExt( "spells_swords_buff_rend_add" )
					+ ".";
			text += "<br/>" + str.fontDamage
					+ GetLocStringByKeyExt( "spells_addcombat_sworddmg_light" )
					+ " " + GetLocStringByKeyExt( "spells_sword_rend_damage" )
					+ ": " + str.fire_dmg + " (50%)"
					+ ","
					+ " " + str.bleeding
					+ "." + "</font>";
		}
	else if ( spellname == 'valerie_devour' )
		{
			text += str.fontItemName + GetLocStringByKeyExt( "spells_valerie_devour" ) + "</font>";
			text += "<br/>" + GetLocStringByKeyExt( "spells_valerie_devour_descr" ) + ".";
			text += "<br/>" + str.fontDamage + "" 
					+ str.damage + ": " 
					+ str.direct_dmg
					+ "." + "</font>";
		}
	else if ( spellname == 'blood_cone' )
		{
			text += str.fontItemName + GetLocStringByKeyExt( "spells_blood_cone" ) + "</font>";
			text += "<br/>" + GetLocStringByKeyExt( "spells_blood_cone_descr" ) + ".";
			text += "<br/>" + str.fontDamage + "" 
					+ str.damage + ": " 
					+ str.bleeding
					+ "." + "</font>";
		}
}

function collect_spell_info_by_item_Assassin( spellname : name, out text : string )
{
	var str								: SpellsStringsSC;

	str = GetMagicVigil().spellsStringStruct;

	if ( spellname == 'assassin_tornado' )
		{
			text += str.fontItemName + GetLocStringByKeyExt( "spells_assassin_tornado" ) + "</font>";
			text += "<br/>" + GetLocStringByKeyExt( "spells_assassin_tornado_descr" ) + ".";
			text += "<br/>" + str.fontDamage + "" 
					+ str.damage + ": " 
					+ str.elem_dmg
					+ ".";
			text += "<br/>"
					+ str.modifier + ": "
					+ str.modifier_trapspec
					+ "." + "</font>";
		}
	else if ( spellname == 'assassin_bless' )
		{
			text += str.fontItemName + GetLocStringByKeyExt( "spells_assassin_bless" ) + "</font>";
			text += "<br/>" + GetLocStringByKeyExt( "spells_assassin_bless_descr" ) + ".";
		}
	else if ( spellname == 'assassin_execution' )
		{
			text += str.fontItemName + GetLocStringByKeyExt( "spells_assassin_execution" ) + "</font>";
			text += "<br/>" + GetLocStringByKeyExt( "spells_assassin_execution_descr" ) + ".";
			text += "<br/>" + str.fontDamage + "" 
					+ str.damage + ": " 
					+ str.direct_dmg
					+ ".";
			text += "<br/>"
					+ str.modifier + ": "
					+ str.modifier_proj
					+ "." + "</font>";
		}
	else if ( spellname == 'assassin_curse' )
		{
			text += str.fontItemName + GetLocStringByKeyExt( "spells_assassin_curse" ) + "</font>";
			text += "<br/>" + GetLocStringByKeyExt( "spells_assassin_curse_descr" ) + ".";
		}
	else if ( spellname == 'assassin_chain' )
		{
			text += str.fontItemName + GetLocStringByKeyExt( "spells_assassin_chain" ) + "</font>";
			text += "<br/>" + GetLocStringByKeyExt( "spells_assassin_chain_descr" ) + ".";
		}
}

function collect_spell_info_by_item_EyeOfTheStorm( spellname : name, out text : string )
{
	var str								: SpellsStringsSC;

	str = GetMagicVigil().spellsStringStruct;

	if ( spellname == 'storm_slow' )
		{
			text += str.fontItemName + GetLocStringByKeyExt( "spells_storm_slow" ) + "</font>";
			text += "<br/>" + GetLocStringByKeyExt( "spells_storm_slow_descr" ) + ".";
		}
	else if ( spellname == 'zeitgeist' )
		{
			text += str.fontItemName + GetLocStringByKeyExt( "spells_zeitgeist" ) + "</font>";
			text += "<br/>" + GetLocStringByKeyExt( "spells_zeitgeist_descr" ) + ".";
		}
	else if ( spellname == 'dead_time' )
		{
			text += str.fontItemName + GetLocStringByKeyExt( "spells_dead_time" ) + "</font>";
			text += "<br/>" + GetLocStringByKeyExt( "spells_dead_time_descr" ) + ".";
		}
		
	else if ( spellname == 'ephemeral_blades' )
		{
			text += str.fontItemName + GetLocStringByKeyExt( "spells_ephemeral_blades_spell" ) + "</font>";
			text += "<br/>" + GetLocStringByKeyExt( "spells_ephemeral_blades_spell_descr" ) + ".";
		}
}

function collect_spell_info_by_item_ClearHorizon( spellname : name, out text : string )
{
	var str								: SpellsStringsSC;

	str = GetMagicVigil().spellsStringStruct;

	if ( spellname == 'hook_spell' )
		{
			text += str.fontItemName + GetLocStringByKeyExt( "spells_hook_spell" ) + "</font>";
			text += "<br/>" + GetLocStringByKeyExt( "spells_hook_spell_descr" ) + ".";
		}
	else if ( spellname == 'invisibility_spell' )
		{
			text += str.fontItemName + GetLocStringByKeyExt( "spells_invisibility_spell" ) + "</font>";
			text += "<br/>" + GetLocStringByKeyExt( "spells_invisibility_spell_descr" ) + ".";
		}
	else if ( spellname == 'blade_of_ulacile' )
		{
			text += str.fontItemName + GetLocStringByKeyExt( "spells_ulacile_blade_spell" ) + "</font>";
			text += "<br/>" + GetLocStringByKeyExt( "spells_ulacile_blade_spell_descr" ) + ".";
			text += "<br/>" + str.fontDamage + "" 
					+ str.damage + ": " 
					+ str.shock_dmg + " (30%)"
					+ "."
					+ " " + str.chance + ": "
					+ GetLocStringByKeyExt( "effect_confusion" )
					+ ".";
			text += "<br/>"
					+ str.modifier + ": "
					+ GetLocStringByKeyExt( "spells_modifier_sword" )
					+ "." + "</font>";
					
			text += "<br/>" + GetLocStringByKeyExt( "spells_swords_buff_rend_add" )
					+ ".";
			text += "<br/>" + str.fontDamage
					+ GetLocStringByKeyExt( "spells_addcombat_sworddmg_light" )
					+ " " + GetLocStringByKeyExt( "spells_sword_rend_damage" )
					+ ": " + str.shock_dmg
					+ "."
					+ " " + str.chance + ": "
					+ GetLocStringByKeyExt( "effect_confusion" )
					+ "." + "</font>";
		}
	else if ( spellname == 'hitokiri' )
		{
			text += str.fontItemName + GetLocStringByKeyExt( "spells_hitokiri_spell" ) + "</font>";
			text += "<br/>" + GetLocStringByKeyExt( "spells_hitokiri_spell_descr" ) + ".";
		}
}

function collect_spell_info_by_item_OldGods( spellname : name, out text : string )
{
	var str								: SpellsStringsSC;

	str = GetMagicVigil().spellsStringStruct;

	if ( spellname == 'old_gods_storm' )
		{
			text += str.fontItemName + GetLocStringByKeyExt( "spells_old_gods_storm" ) + "</font>";
			text += "<br/>" + GetLocStringByKeyExt( "spells_old_gods_storm_descr" ) + ".";
			text += "<br/>" + GetLocStringByKeyExt( "spells_around_targets" ) + ".";
			text += "<br/>" + str.fontDamage + "" 
					+ str.damage + ": " 
					+ str.shock_dmg
					+ ".";
			text += "<br/>"
					+ str.modifier + ": "
					+ str.modifier_storm
					+ "." + "</font>";
		}
	else if ( spellname == 'ardent' )
		{
			text += str.fontItemName + GetLocStringByKeyExt( "spells_ardent" ) + "</font>";
			text += "<br/>" + GetLocStringByKeyExt( "spells_ardent_descr" ) + ".";
		}
	else if ( spellname == 'old_gods_stream' )
		{
			text += str.fontItemName + GetLocStringByKeyExt( "spells_old_gods_stream" ) + "</font>";
			text += "<br/>" + GetLocStringByKeyExt( "spells_old_gods_stream_descr" ) + ".";
			text += "<br/>" + str.fontDamage + "" 
					+ str.damage + ": " 
					+ str.shock_dmg + ", "
					+ str.fire_dmg + ", "
					+ GetLocStringByKeyExt( "SlowdownEffect" )
					+ "."
					+ "<br/>" + str.chance + ": "
					+ str.burning
					+ ".";
			text += "<br/>"
					+ str.modifier + ": "
					+ str.modifier_stream
					+ "." + "</font>";
		}
	else if ( spellname == 'sunspear' )
		{
			text += str.fontItemName + GetLocStringByKeyExt( "spells_sunspear" ) + "</font>";
			text += "<br/>" + GetLocStringByKeyExt( "spells_sunspear_descr" ) + ".";
			text += "<br/>" + GetLocStringByKeyExt( "spells_small_radius" ) + ".";
			text += "<br/>" + str.fontDamage + "" 
					+ str.damage + " " + str.damage_decrease + ": " 
					+ str.shock_dmg + ", "
					+ str.fire_dmg
					+ ".";
			text += "<br/>"
					+ str.modifier + ": "
					+ str.modifier_proj
					+ "." + "</font>";
		}
	else if ( spellname == 'electric_blast' )
		{
			text += str.fontItemName + GetLocStringByKeyExt( "spells_electric_blast" ) + "</font>";
			text += "<br/>" + GetLocStringByKeyExt( "spells_electric_blast_descr" ) + ".";
			text += "<br/>" + GetLocStringByKeyExt( "spells_around_targets" ) + ".";
			text += "<br/>" + str.fontDamage + "" 
					+ str.damage + " " + str.damage_decrease + ": " 
					+ str.shock_dmg
					+ ".";
			text += "<br/>"
					+ str.modifier + ": "
					+ str.modifier_blast
					+ "." + "</font>";
		}
}

function collect_spell_info_by_item_Lukatiel( spellname : name, out text : string )
{
	var str								: SpellsStringsSC;

	str = GetMagicVigil().spellsStringStruct;

	if ( spellname == 'lukatiel_sword' )
		{
			text += str.fontItemName + GetLocStringByKeyExt( "spells_lukatiel_sword" ) + "</font>";
			text += "<br/>" + GetLocStringByKeyExt( "spells_lukatiel_sword_descr" ) + ".";
			text += "<br/>" + str.fontDamage + "" 
					+ str.modifier + ": "
					+ GetLocStringByKeyExt( "spells_modifier_sword_attack" )
					+ "." + "</font>";
			text += "<br/>" + GetLocStringByKeyExt( "spells_lukatiel_sword_add" ) + ".";
			
		}
	else if ( spellname == 'sword_yrden_cone' )
		{
			text += str.fontItemName + GetLocStringByKeyExt( "spells_sword_yrden_cone" ) + "</font>";
			text += "<br/>" + GetLocStringByKeyExt( "spells_sword_yrden_cone_descr" ) + ".";
			text += "<br/>" + str.fontDamage + "" 
					+ str.damage + ": " 
					+ str.shock_dmg + ", "
					+ GetLocStringByKeyExt( "SlowdownEffect" )
					+ ".";
			text += "<br/>"
					+ str.modifier + ": "
					+ GetLocStringByKeyExt( "spells_modifier_sword" )
					+ "." + "</font>";
		}
	else if ( spellname == 'sword_quen_cone' )
		{
			text += str.fontItemName + GetLocStringByKeyExt( "spells_sword_quen_cone" ) + "</font>";
			text += "<br/>" + GetLocStringByKeyExt( "spells_sword_quen_cone_descr" ) + ".";
			text += "<br/>" + str.fontDamage + "" 
					+ str.damage + ": " 
					+ str.fire_dmg + ", "
					+ str.poison_dmg
					+ "."
					+ "<br/>" + str.chance + ": "
					+ str.poison
					+ ".";
			text += "<br/>"
					+ str.modifier + ": "
					+ GetLocStringByKeyExt( "spells_modifier_sword" )
					+ "." + "</font>";
		}
	else if ( spellname == 'sword_igni_cone' )
		{
			text += str.fontItemName + GetLocStringByKeyExt( "spells_sword_igni_cone" ) + "</font>";
			text += "<br/>" + GetLocStringByKeyExt( "spells_sword_igni_cone_descr" ) + ".";
			text += "<br/>" + str.fontDamage + "" 
					+ str.damage + ": " 
					+ str.fire_dmg
					+ "."
					+ "<br/>" + str.chance + ": "
					+ str.burning
					+ ".";
			text += "<br/>"
					+ str.modifier + ": "
					+ GetLocStringByKeyExt( "spells_modifier_sword" )
					+ "." + "</font>";
		}
	else if ( spellname == 'sword_axii_cone' )
		{
			text += str.fontItemName + GetLocStringByKeyExt( "spells_sword_axii_cone" ) + "</font>";
			text += "<br/>" + GetLocStringByKeyExt( "spells_sword_axii_cone_descr" ) + ".";
			text += "<br/>" + str.fontDamage + "" 
					+ str.damage + ": " 
					+ str.frost_dmg + ", "
					+ GetLocStringByKeyExt( "SlowdownEffect" )
					+ ".";
			text += "<br/>"
					+ str.modifier + ": "
					+ GetLocStringByKeyExt( "spells_modifier_sword" )
					+ "." + "</font>";
		}
	else if ( spellname == 'sword_aard_cone' )
		{
			text += str.fontItemName + GetLocStringByKeyExt( "spells_sword_aard_cone" ) + "</font>";
			text += "<br/>" + GetLocStringByKeyExt( "spells_sword_aard_cone_descr" ) + ".";
			text += "<br/>" + str.fontDamage + "" 
					+ str.damage + ": " 
					+ str.force_dmg
					+ "."
					+ "<br/>" + str.chance + ": "
					+ GetLocStringByKeyExt( "spells_knockdown_descr" )
					+ ".";
			text += "<br/>"
					+ str.modifier + ": "
					+ GetLocStringByKeyExt( "spells_modifier_sword" )
					+ "." + "</font>";
					
		}
}

function get_spellinfo_lukatiel( spellname : string, out text : string )
{
	var xbow_name							: string;
	var str								: SpellsStringsSC;

	str = GetMagicVigil().spellsStringStruct;

	switch( spellname )
	{
		case "Yrden":
			{
				if ( thePlayer.CanUseSkill(S_Sword_s02) && is_holding_sword_spells() )
				{
					text += "<br/><br/>";
					text += "<font face=\"$BoldFont\">" + GetLocStringByKeyExt( "skill_name_sword_s2" ) + "</font>";
					text += "<br/>";
					text += str.fontItemName + GetLocStringByKeyExt( "spells_sword_yrden_rend" ) + "</font>";
					text += "<br/>" + str.fontDamage + "" 
							+ GetLocStringByKeyExt( "spells_addcombat_sworddmg" ) + " " + GetLocStringByKeyExt( "spells_sword_rend_damage" ) + ": " 
							+ str.shock_dmg
							+ ".";
				}
						
				if ( theGame.GetInGameConfigWrapper().GetVarValue('magic_spells_main', 'enable_crossbow_effects') )
				{
					if ( spells_has_crossbow_equipped( xbow_name ) )
					{
						text += "<br/><br/>";
						text += "<font face=\"$BoldFont\">" + xbow_name + "</font>";
						text += "<br/>";
						text += str.fontItemName + GetLocStringByKeyExt( "spells_sword_yrden_xbow" ) + "</font>";
						text += "<br/>" + GetLocStringByKeyExt( "spells_small_radius" ) + ".";
						text += "<br/>" + str.fontDamage + "" 
								+ str.damage + ": " 
								+ str.shock_dmg
								+ ".";
						text += "<br/>"
								+ str.modifier + ": "
								+ str.modifier_proj + ", " + GetLocStringByKeyExt( "spells_modifier_xbow" )
								+ "." + "</font>";
								
					}
				}
			}
			break;
		case "Quen":
			{
				if ( thePlayer.CanUseSkill(S_Sword_s02) && is_holding_sword_spells() )
				{
					text += "<br/><br/>";
					text += "<font face=\"$BoldFont\">" + GetLocStringByKeyExt( "skill_name_sword_s2" ) + "</font>";
					text += "<br/>";
					text += str.fontItemName + GetLocStringByKeyExt( "spells_sword_quen_rend" ) + "</font>";
					text += "<br/>" + str.fontDamage + "" 
							+ GetLocStringByKeyExt( "spells_addcombat_sworddmg" ) + " " + GetLocStringByKeyExt( "spells_sword_rend_damage" ) + ": " 
							+ str.poison_dmg
							+ "."
							+ "<br/>" + str.chance + ": "
							+ str.poison
							+ ".";
				}
						
				if ( theGame.GetInGameConfigWrapper().GetVarValue('magic_spells_main', 'enable_crossbow_effects') )
				{
					if ( spells_has_crossbow_equipped( xbow_name ) )
					{
						text += "<br/><br/>";
						text += "<font face=\"$BoldFont\">" + xbow_name + "</font>";
						text += "<br/>";
						text += str.fontItemName + GetLocStringByKeyExt( "spells_sword_quen_xbow" ) + "</font>";
						text += "<br/>" + GetLocStringByKeyExt( "spells_sword_quen_xbow_descr" ) + ".";
						text += "<br/>" + str.fontDamage + "" 
								+ str.damage + ": " 
								+ str.shock_dmg
								+ ".";
						text += "<br/>"
								+ str.modifier + ": "
								+ str.modifier_wavefar + ", " + GetLocStringByKeyExt( "spells_modifier_xbow" )
								+ "." + "</font>";
					}
				}
			}
			break;
		case "Igni":
			{
				if ( thePlayer.CanUseSkill(S_Sword_s02) && is_holding_sword_spells() )
				{
					text += "<br/><br/>";
					text += "<font face=\"$BoldFont\">" + GetLocStringByKeyExt( "skill_name_sword_s2" ) + "</font>";
					text += "<br/>";
					text += str.fontItemName + GetLocStringByKeyExt( "spells_sword_igni_rend" ) + "</font>";
					text += "<br/>" + str.fontDamage + "" 
							+ GetLocStringByKeyExt( "spells_addcombat_sworddmg" ) + " " + GetLocStringByKeyExt( "spells_sword_rend_damage" ) + ": " 
							+ str.fire_dmg
							+ "."
							+ "<br/>" + str.chance + ": "
							+ str.burning
							+ ".";
				}
					
				if ( theGame.GetInGameConfigWrapper().GetVarValue('magic_spells_main', 'enable_crossbow_effects') )
				{
					if ( spells_has_crossbow_equipped( xbow_name ) )
					{
						text += "<br/><br/>";
						text += "<font face=\"$BoldFont\">" + xbow_name + "</font>";
						text += "<br/>";
						text += str.fontItemName + GetLocStringByKeyExt( "spells_sword_igni_xbow" ) + "</font>";
						text += "<br/>" + GetLocStringByKeyExt( "spells_pierce_target" ) + ".";
						text += "<br/>" + str.fontDamage + "" 
								+ str.damage + ": " 
								+ str.fire_dmg
								+ "."
								+ "<br/>" + str.chance + ": "
								+ str.burning
								+ ".";
						text += "<br/>"
								+ str.modifier + ": "
								+ str.modifier_proj + ", " + GetLocStringByKeyExt( "spells_modifier_xbow" )
								+ "." + "</font>";
					}
				}
			}
			break;
		case "Axii":
			{
				if ( thePlayer.CanUseSkill(S_Sword_s02) && is_holding_sword_spells() )
				{
					text += "<br/><br/>";
					text += "<font face=\"$BoldFont\">" + GetLocStringByKeyExt( "skill_name_sword_s2" ) + "</font>";
					text += "<br/>";
					text += str.fontItemName + GetLocStringByKeyExt( "spells_sword_axii_rend" ) + "</font>";
					text += "<br/>" + str.fontDamage + "" 
							+ GetLocStringByKeyExt( "spells_addcombat_sworddmg" ) + " " + GetLocStringByKeyExt( "spells_sword_rend_damage" ) + ": " 
							+ str.frost_dmg + ", "
							+ GetLocStringByKeyExt( "SlowdownEffect" )
							+ "."
							+ "<br/>" + str.chance + ": "
							+ GetLocStringByKeyExt( "spells_frozen_descr" )
							+ ".";
				}
						
				if ( theGame.GetInGameConfigWrapper().GetVarValue('magic_spells_main', 'enable_crossbow_effects') )
				{
					if ( spells_has_crossbow_equipped( xbow_name ) )
					{
						text += "<br/><br/>";
						text += "<font face=\"$BoldFont\">" + xbow_name + "</font>";
						text += "<br/>";
						text += str.fontItemName + GetLocStringByKeyExt( "spells_sword_axii_xbow" ) + "</font>";
						text += "<br/>" + GetLocStringByKeyExt( "spells_small_radius" ) + ".";
						text += "<br/>" + str.fontDamage + "" 
								+ str.damage + ": " 
								+ GetLocStringByKeyExt( "SlowdownEffect" )
								+ "." + "</font>";
					}
				}
			}
			break;
		case "Aard":
			{
				if ( thePlayer.CanUseSkill(S_Sword_s02) && is_holding_sword_spells() )
				{
					text += "<br/><br/>";
					text += "<font face=\"$BoldFont\">" + GetLocStringByKeyExt( "skill_name_sword_s2" ) + "</font>";
					text += "<br/>";
					text += str.fontItemName + GetLocStringByKeyExt( "spells_sword_aard_rend" ) + "</font>";
					text += "<br/>" + str.fontDamage + "" 
							+ GetLocStringByKeyExt( "spells_addcombat_sworddmg" ) + " " + GetLocStringByKeyExt( "spells_sword_rend_damage" ) + ": " 
							+ str.force_dmg
							+ "."
							+ "<br/>" + str.chance + ": "
							+ str.bleeding + ", "
							+ GetLocStringByKeyExt( "spells_knockdown_descr" )
							+ ".";
				}
				
				if ( theGame.GetInGameConfigWrapper().GetVarValue('magic_spells_main', 'enable_crossbow_effects') )
				{
					if ( spells_has_crossbow_equipped( xbow_name ) )
					{
						text += "<br/><br/>";
						text += "<font face=\"$BoldFont\">" + xbow_name + "</font>";
						text += "<br/>";
						text += str.fontItemName + GetLocStringByKeyExt( "spells_sword_aard_xbow" ) + "</font>";
						text += "<br/>" + GetLocStringByKeyExt( "spells_pierce_target" ) + ".";
						text += "<br/>" + str.fontDamage + "" 
								+ str.damage + ": " 
								+ str.force_dmg + ", "
								+ str.bleeding
								+ "."
								+ "<br/>" + str.chance + ": "
								+ GetLocStringByKeyExt( "spells_knockdown_descr" )
								+ ".";
						text += "<br/>"
								+ str.modifier + ": "
								+ str.modifier_proj + ", " + GetLocStringByKeyExt( "spells_modifier_xbow" )
								+ "." + "</font>";
					}
				}
			}
			break;
		default:		
			break;
	}
}




