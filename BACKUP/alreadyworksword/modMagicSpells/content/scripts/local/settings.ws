function get_player_level_cones_far() : int
{	return StringToInt( theGame.GetInGameConfigWrapper().GetVarValue( 'magic_spells', 'spells_damage_cones_far' ) );					}
				
function get_player_level_cones() : int				
{	return StringToInt( theGame.GetInGameConfigWrapper().GetVarValue( 'magic_spells', 'spells_damage_cones' ) );						}
				
function get_streams_increase() : float				
{	return StringToFloat( theGame.GetInGameConfigWrapper().GetVarValue( 'magic_spells', 'spells_damage_streams' ) );					}
				
function get_player_level_traps() : int				
{	return StringToInt( theGame.GetInGameConfigWrapper().GetVarValue( 'magic_spells', 'spells_damage_traps' ) );						}
				
function get_player_level_blasts() : int				
{	return StringToInt( theGame.GetInGameConfigWrapper().GetVarValue( 'magic_spells', 'spells_damage_blasts' ) );						}
				
function get_player_level_projectiles() : int				
{	return StringToInt( theGame.GetInGameConfigWrapper().GetVarValue( 'magic_spells', 'spells_damage_projectiles' ) );					}
				
function get_spellpower_mult() : float				
{	return StringToFloat( theGame.GetInGameConfigWrapper().GetVarValue( 'magic_spells', 'spells_spellpower_mult' ) );					}
				
function get_overall_mult() : float				
{	return StringToFloat( theGame.GetInGameConfigWrapper().GetVarValue( 'magic_spells', 'spells_overall_increase' ) );					}
				
function get_monsters_mult() : float				
{	return StringToFloat( theGame.GetInGameConfigWrapper().GetVarValue( 'magic_spells', 'spells_monsters_mult' ) );						}
				
function get_special_traps_mult() : float				
{	return StringToFloat( theGame.GetInGameConfigWrapper().GetVarValue( 'magic_spells', 'spells_damage_traps_sp' ) );					}

function get_stamina_cost_mult() : float
{	return StringToFloat( theGame.GetInGameConfigWrapper().GetVarValue( 'magic_spells_main', 'spells_stamina_cost_mult' ) );			}

function get_stamina_cost_mult_streams() : float
{	return StringToFloat( theGame.GetInGameConfigWrapper().GetVarValue( 'magic_spells_main', 'spells_stamina_cost_mult_str' ) );		}

function get_stamina_delay_mult() : float
{	return StringToFloat( theGame.GetInGameConfigWrapper().GetVarValue( 'magic_spells_main', 'spells_stamina_delay_mult' ) );			}

function Spells_camera_streams( out x : float, out y : float, out z : float ) : Bool
{
	x = StringToFloat( theGame.GetInGameConfigWrapper().GetVarValue( 'magic_spells_camera', 'camera_stream_pos_x' ) );
	y = StringToFloat( theGame.GetInGameConfigWrapper().GetVarValue( 'magic_spells_camera', 'camera_stream_pos_y' ) );
	z = StringToFloat( theGame.GetInGameConfigWrapper().GetVarValue( 'magic_spells_camera', 'camera_stream_pos_z' ) );
	
	return GetMagicVigil().IsAlt();
}
function Spells_camera_manual_aiming( out x : float, out y : float, out z : float ) : Bool
{
	x = StringToFloat( theGame.GetInGameConfigWrapper().GetVarValue( 'magic_spells_camera', 'camera_aiming_pos_x' ) );
	y = StringToFloat( theGame.GetInGameConfigWrapper().GetVarValue( 'magic_spells_camera', 'camera_aiming_pos_y' ) );
	z = StringToFloat( theGame.GetInGameConfigWrapper().GetVarValue( 'magic_spells_camera', 'camera_aiming_pos_z' ) );
	
	return GetMagicVigil().is_in_manual_aiming;
}

function get_imbued_swords_mult() : float
{	return StringToFloat( theGame.GetInGameConfigWrapper().GetVarValue( 'magic_spells', 'spells_imb_swords_sp_mult' ) );				}

function get_shields_ret_damage() : float
{	return StringToFloat( theGame.GetInGameConfigWrapper().GetVarValue( 'magic_spells', 'spells_shields_ret_dmg_mult' ) );				}

function get_shields_red_damage() : float
{	return StringToFloat( theGame.GetInGameConfigWrapper().GetVarValue( 'magic_spells', 'spells_shields_red_dmg_mult' ) );				}

function get_spells_dismember_chance() : float
{	return StringToFloat( theGame.GetInGameConfigWrapper().GetVarValue( 'magic_spells', 'spells_dismember_chance' ) );					}

function get_player_level_meteors() : int				
{	return StringToInt( theGame.GetInGameConfigWrapper().GetVarValue( 'magic_spells', 'spells_damage_meteors' ) );						}

function get_player_level_iceblast() : int				
{	return StringToInt( theGame.GetInGameConfigWrapper().GetVarValue( 'magic_spells', 'spells_damage_iceblast' ) );						}

function get_player_level_guilegmet() : int				
{	return StringToInt( theGame.GetInGameConfigWrapper().GetVarValue( 'magic_spells', 'spells_damage_quilegmet' ) );					}




function sp_fire_dmg_mod() : float
{	return StringToFloat( theGame.GetInGameConfigWrapper().GetVarValue( 'magic_spells', 'spells_fire_dmg_increase' ) );					}

function sp_elem_dmg_mod() : float
{	return StringToFloat( theGame.GetInGameConfigWrapper().GetVarValue( 'magic_spells', 'spells_elem_dmg_increase' ) );					}

function sp_pois_dmg_mod() : float
{	return StringToFloat( theGame.GetInGameConfigWrapper().GetVarValue( 'magic_spells', 'spells_pois_dmg_increase' ) );					}

function sp_shock_dmg_mod() : float
{	return StringToFloat( theGame.GetInGameConfigWrapper().GetVarValue( 'magic_spells', 'spells_shock_dmg_increase' ) );				}

function sp_frost_dmg_mod() : float
{	return StringToFloat( theGame.GetInGameConfigWrapper().GetVarValue( 'magic_spells', 'spells_frost_dmg_increase' ) );				}

function sp_force_dmg_mod() : float
{	return StringToFloat( theGame.GetInGameConfigWrapper().GetVarValue( 'magic_spells', 'spells_force_dmg_increase' ) );				}

function sp_direct_dmg_mod() : float
{	return StringToFloat( theGame.GetInGameConfigWrapper().GetVarValue( 'magic_spells', 'spells_direct_dmg_increase' ) );				}




function get_storm_dmg_mod() : float
{	return StringToFloat( theGame.GetInGameConfigWrapper().GetVarValue( 'magic_spells', 'spells_damage_storm' ) );						}




function get_sword_spells_dmg_mod() : float
{	return StringToFloat( theGame.GetInGameConfigWrapper().GetVarValue( 'magic_spells', 'spells_sword_spells_dmg_mlt' ) );				}

function get_xbow_spells_dmg_mod() : float
{	return StringToFloat( theGame.GetInGameConfigWrapper().GetVarValue( 'magic_spells', 'spells_xbow_spells_dmg_mlt' ) );				}


function get_player_level_swordless() : int				
{	return StringToInt( theGame.GetInGameConfigWrapper().GetVarValue( 'magic_spells', 'spells_damage_swordless' ) );					}




function get_stamina_cost_mult_swordless() : float
{	return StringToFloat( theGame.GetInGameConfigWrapper().GetVarValue( 'magic_spells_main', 'spells_stamina_cost_swordless' ) );		}
function get_stamina_delay_mult_swordless() : float
{	return StringToFloat( theGame.GetInGameConfigWrapper().GetVarValue( 'magic_spells_main', 'spells_stamina_delay_swordless' ) );		}


function get_stamina_cost_mult_man_aim() : float
{	return StringToFloat( theGame.GetInGameConfigWrapper().GetVarValue( 'magic_spells_main', 'spells_stamina_cost_man_aim' ) );			}
function get_stamina_delay_mult_man_aim() : float
{	return StringToFloat( theGame.GetInGameConfigWrapper().GetVarValue( 'magic_spells_main', 'spells_stamina_delay_man_aim' ) );		}


function get_manual_aiming_dmg_mod() : float				
{	return StringToFloat( theGame.GetInGameConfigWrapper().GetVarValue( 'magic_spells', 'spells_damage_manaim_mod' ) );					}

function sp_rage_adr_prioriy() : bool
{
	if ( theGame.GetInGameConfigWrapper().GetVarValue('magic_spells_main', 'sp_rage_adr_prio') )
	{
		return true;
	}
	else
	{
		return false;
	}
}

function is_rad_menu_scroll_choosing_spells() : bool	// NEXTGEN
{	
	if ( Spells_OldGame() || Spells_VladUi() )
	{
		return false;
	}
	else
	{
		return theGame.GetInGameConfigWrapper().GetVarValue('magic_spells_main', 'choose_last_scrolled_item');					
	}
}
