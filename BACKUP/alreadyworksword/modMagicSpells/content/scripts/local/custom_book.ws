function MagicSpellToName_part1( spell : name, out nam : string ) : bool
{
	var found		: bool;
	
	found = true;
	
			if ( spell == 'winter_souls_tornado'  				) 	{ 	nam = GetLocStringByKeyExt( "spells_winter_souls_tornado" ); 	}
	else 	if ( spell == 'winter_souls_shield'  				) 	{ 	nam = GetLocStringByKeyExt( "spells_winter_souls_shield" ); 	}
	else	if ( spell == 'winter_souls_stream' 				) 	{ 	nam = GetLocStringByKeyExt( "spells_winter_souls_stream" ); 	}
	else	if ( spell == 'winter_souls_cone'  					) 	{ 	nam = GetLocStringByKeyExt( "spells_winter_souls_cone" ); 		}
	else	if ( spell == 'winter_souls_blast'  				) 	{ 	nam = GetLocStringByKeyExt( "spells_winter_souls_blast" ); 		}
				
	else 	if ( spell == 'meteor_fire'  						) 	{ 	nam = GetLocStringByKeyExt( "spells_meteor_fire" ); 			}
					
	else	if ( spell == 'meteor_frost' 						) 	{ 	nam = GetLocStringByKeyExt( "spells_meteor_frost" ); 			}
			
	else	if ( spell == 'iceblast'  							) 	{ 	nam = GetLocStringByKeyExt( "spells_iceblast" ); 				}
		
	else	if ( spell == 'fire_vortex'  						) 	{ 	nam = GetLocStringByKeyExt( "spells_fire_vortex" ); 			}
	else	if ( spell == 'quileg_shield'  						) 	{ 	nam = GetLocStringByKeyExt( "spells_quileg_shield" ); 			}
	else	if ( spell == 'quileg_stream'  						) 	{ 	nam = GetLocStringByKeyExt( "spells_quileg_stream" ); 			}
	else	if ( spell == 'quileg_meteors'  					) 	{ 	nam = GetLocStringByKeyExt( "spells_quileg_meteors" ); 			}
	else	if ( spell == 'quileg_blast'  						) 	{ 	nam = GetLocStringByKeyExt( "spells_quileg_blast" ); 			}
					
	else	if ( spell == 'old_gods_storm'  					) 	{ 	nam = GetLocStringByKeyExt( "spells_old_gods_storm" ); 			}
	else	if ( spell == 'old_gods_stream'  					) 	{ 	nam = GetLocStringByKeyExt( "spells_old_gods_stream" ); 		}
	else	if ( spell == 'sunspear'  							) 	{ 	nam = GetLocStringByKeyExt( "spells_sunspear" ); 				}		
	else	if ( spell == 'electric_blast'  					) 	{ 	nam = GetLocStringByKeyExt( "spells_electric_blast" ); 			}
					
	else	if ( spell == 'blood_moon_trap'  					) 	{ 	nam = GetLocStringByKeyExt( "spells_blood_moon_trap" ); 		}
	else	if ( spell == 'valerie_stream'  					) 	{ 	nam = GetLocStringByKeyExt( "spells_valerie_stream" ); 			}
	else	if ( spell == 'valerie_devour'  					) 	{ 	nam = GetLocStringByKeyExt( "spells_valerie_devour" ); 			}
	else	if ( spell == 'blood_cone'  						) 	{ 	nam = GetLocStringByKeyExt( "spells_blood_cone" ); 				}	
			
	else 	if ( spell == 'assassin_tornado'  					) 	{ 	nam = GetLocStringByKeyExt( "spells_assassin_tornado" ); 		}
	else	if ( spell == 'assassin_bless' 						) 	{ 	nam = GetLocStringByKeyExt( "spells_assassin_bless" ); 			}
	else	if ( spell == 'assassin_curse'  					) 	{ 	nam = GetLocStringByKeyExt( "spells_assassin_curse" ); 			}
			
	else	if ( spell == 'storm_slow'  						) 	{ 	nam = GetLocStringByKeyExt( "spells_storm_slow" ); 				}
			
	else 	if ( spell == 'invisibility_spell'  				) 	{ 	nam = GetLocStringByKeyExt( "spells_invisibility_spell" ); 		}
	
	else	if ( spell == 'black_fire_trap' 					) 	{ 	nam = GetLocStringByKeyExt( "spells_black_fire_trap" ); 		}
	else	if ( spell == 'black_fire_shield'  					) 	{ 	nam = GetLocStringByKeyExt( "spells_black_fire_shield" ); 		}
	else	if ( spell == 'black_fire_stream'  					) 	{ 	nam = GetLocStringByKeyExt( "spells_black_fire_stream" ); 		}
	else	if ( spell == 'black_fire_projectile'  				) 	{ 	nam = GetLocStringByKeyExt( "spells_black_fire_projectile" ); 	}
	else	if ( spell == 'black_fire_cone'  					) 	{ 	nam = GetLocStringByKeyExt( "spells_black_fire_cone" ); 		}
			
	else	if ( spell == 'fire_gnosis_trap'  					) 	{ 	nam = GetLocStringByKeyExt( "spells_fire_gnosis_trap" ); 		}
	else	if ( spell == 'fire_gnosis_stream'  				) 	{ 	nam = GetLocStringByKeyExt( "spells_fire_gnosis_stream" ); 		}
	else	if ( spell == 'fire_gnosis_fireball'  				) 	{ 	nam = GetLocStringByKeyExt( "spells_fire_gnosis_fireball" ); 	}
	else	if ( spell == 'fire_gnosis_cone'  					) 	{ 	nam = GetLocStringByKeyExt( "spells_fire_gnosis_cone" ); 		}
		
	else	if ( spell == 'permafrost_trap'  					) 	{ 	nam = GetLocStringByKeyExt( "spells_permafrost_trap" ); 		}
	else	if ( spell == 'permafrost_spear'  					) 	{ 	nam = GetLocStringByKeyExt( "spells_permafrost_spear" ); 		}
	else	if ( spell == 'permafrost_cone'  					) 	{ 	nam = GetLocStringByKeyExt( "spells_permafrost_cone" ); 		}
			
	else	if ( spell == 'stone_golem'  						) 	{ 	nam = GetLocStringByKeyExt( "spells_stone_golem" ); 			}
	else	if ( spell == 'stone_line'  						) 	{ 	nam = GetLocStringByKeyExt( "spells_stone_line" ); 				}
	else	if ( spell == 'stone_projectile'  					) 	{ 	nam = GetLocStringByKeyExt( "spells_stone_projectile" ); 		}
	else 	if ( spell == 'stone_area'  						) 	{ 	nam = GetLocStringByKeyExt( "spells_stone_area" ); 				}
			
	else	if ( spell == 'ice_golem' 							) 	{ 	nam = GetLocStringByKeyExt( "spells_ice_golem" ); 				}
	else	if ( spell == 'ice_line'  							) 	{ 	nam = GetLocStringByKeyExt( "spells_ice_line" ); 				}
	else	if ( spell == 'iceentity_projectile'  				) 	{ 	nam = GetLocStringByKeyExt( "spells_iceentity_projectile" ); 	}
	else 	if ( spell == 'ice_area'  							) 	{ 	nam = GetLocStringByKeyExt( "spells_ice_area" ); 				}
			
	else	if ( spell == 'fire_golem' 							) 	{ 	nam = GetLocStringByKeyExt( "spells_fire_golem" ); 				}
	else	if ( spell == 'fire_line'  							) 	{ 	nam = GetLocStringByKeyExt( "spells_fire_line" ); 				}
	else	if ( spell == 'fireentity_projectile'  				) 	{ 	nam = GetLocStringByKeyExt( "spells_fireentity_projectile" ); 	}
	else	if ( spell == 'fire_area'  							) 	{ 	nam = GetLocStringByKeyExt( "spells_fire_area" ); 				}
	// MEMORY NEAR EXHAUSTING

	else 
	{ 
		found = false; 
	}
	
	return found;
}

function MagicSpellToName_part2( spell : name, out nam : string ) : bool
{
	var found		: bool;
	
	found = true;

			if ( spell == 'great_swamp_trap'  					) 	{ 	nam = GetLocStringByKeyExt( "spells_great_swamp_trap" ); 		}
	else	if ( spell == 'great_swamp_stream'  				) 	{ 	nam = GetLocStringByKeyExt( "spells_great_swamp_stream" ); 		}
	else	if ( spell == 'great_swamp_venom'  					) 	{ 	nam = GetLocStringByKeyExt( "spells_great_swamp_venom" ); 		}
	else	if ( spell == 'great_swamp_cone'  					) 	{ 	nam = GetLocStringByKeyExt( "spells_great_swamp_cone" ); 		}
		
	else	if ( spell == 'energy_circle'  						) 	{ 	nam = GetLocStringByKeyExt( "spells_energy_circle" ); 			}
	else	if ( spell == 'energy_shield'  						) 	{ 	nam = GetLocStringByKeyExt( "spells_energy_shield" ); 			}
	else	if ( spell == 'energy_stream'  						) 	{ 	nam = GetLocStringByKeyExt( "spells_energy_stream" ); 			}
	else	if ( spell == 'energy_lightning'  					) 	{ 	nam = GetLocStringByKeyExt( "spells_energy_lightning" ); 		}
	else	if ( spell == 'energy_cone'  						) 	{ 	nam = GetLocStringByKeyExt( "spells_energy_cone" ); 			}
		
	else	if ( spell == 'black_panther'  						) 	{ 	nam = GetLocStringByKeyExt( "spells_black_panther" ); 			}
	else	if ( spell == 'witch_root'  						) 	{ 	nam = GetLocStringByKeyExt( "spells_witch_root" ); 				}
	else 	if ( spell == 'rootstrain'  						) 	{ 	nam = GetLocStringByKeyExt( "spells_rootstrain" ); 				}
		
	else	if ( spell == 'arena_of_dancers' 					) 	{ 	nam = GetLocStringByKeyExt( "spells_arena_of_dancers" ); 		}
		
	else	if ( spell == 'torn_veil'  							) 	{ 	nam = GetLocStringByKeyExt( "spells_torn_veil" ); 				}
	else	if ( spell == 'abyss_watcher'  						) 	{ 	nam = GetLocStringByKeyExt( "spells_abyss_watcher" ); 			}
	else 	if ( spell == 'grave_flame'  						) 	{ 	nam = GetLocStringByKeyExt( "spells_grave_flame" ); 			}
		
	else 	if ( spell == 'transference_spell'  				) 	{ 	nam = GetLocStringByKeyExt( "spells_transference_spell" ); 		}
		
	else 	if ( spell == 'carry_spell'  						) 	{ 	nam = GetLocStringByKeyExt( "spells_carry_spell" ); 			}
	
	else 	if ( spell == 'lukatiel_sword'  					) 	{ 	nam = GetLocStringByKeyExt( "spells_lukatiel_sword" ); 			}
	else 	if ( spell == 'space_distort_spell'  				) 	{ 	nam = GetLocStringByKeyExt( "spells_space_distort_spell" ); 	}
	
	else 	if ( spell == 'death_from_behind'  					) 	{ 	nam = GetLocStringByKeyExt( "spells_death_from_behind" ); 		}
	
	else 	if ( spell == 'moon_dagger'  						) 	{ 	nam = GetLocStringByKeyExt( "spells_moon_dagger_spell" ); 		}
	
	else 	if ( spell == 'sand_pillars'  						) 	{ 	nam = GetLocStringByKeyExt( "spells_sand_pillars_spell" ); 		}
	
	else 	if ( spell == 'permafrost_stream'  					) 	{ 	nam = GetLocStringByKeyExt( "spells_permafrost_stream_spell" ); }
	
	else 	if ( spell == 'light_source_spell'  				) 	{ 	nam = GetLocStringByKeyExt( "spells_light_source_spell" ); 		}
	
	else 	if ( spell == 'dead_time'  							) 	{ 	nam = GetLocStringByKeyExt( "spells_dead_time" ); 				}
	
	else 	if ( spell == 'ardat_bow'  							) 	{ 	nam = GetLocStringByKeyExt( "spells_ardat_bow" ); 				}
	
	else 	if ( spell == 'pure_existence'  					) 	{ 	nam = GetLocStringByKeyExt( "spells_pure_existence" ); 			}
	
	else 	if ( spell == 'assassin_execution'  				) 	{ 	nam = GetLocStringByKeyExt( "spells_assassin_execution" ); 		}
	
	else 	if ( spell == 'assassin_chain'  					) 	{ 	nam = GetLocStringByKeyExt( "spells_assassin_chain" ); 			}
	
	else 	if ( spell == 'zeitgeist'  							) 	{ 	nam = GetLocStringByKeyExt( "spells_zeitgeist" ); 				}
	
	else 	if ( spell == 'death_harbinger'  					) 	{ 	nam = GetLocStringByKeyExt( "spells_death_harbinger" ); 		}
	
	else 	if ( spell == 'ardent'  							) 	{ 	nam = GetLocStringByKeyExt( "spells_ardent" ); 					}
	
	else 	if ( spell == 'spells_seeker'  						) 	{ 	nam = GetLocStringByKeyExt( "spells_seeker_spell" ); 			}
	
	else 	if ( spell == 'hybernation'  						) 	{ 	nam = GetLocStringByKeyExt( "spells_permafrost_hybernation" ); 	}
	
	else 	if ( spell == 'teleportation_spell'  				) 	{ 	nam = GetLocStringByKeyExt( "spells_teleportation_spell" ); 	}
	
	else 	if ( spell == 'exile'  								) 	{ 	nam = GetLocStringByKeyExt( "spells_exile_spell" ); 			}
	
	else 	if ( spell == 'theta_weapon'  						) 	{ 	nam = GetLocStringByKeyExt( "spells_theta_weapon_spell" ); 		}
	
	else 	if ( spell == 'ephemeral_blades'  					) 	{ 	nam = GetLocStringByKeyExt( "spells_ephemeral_blades_spell" ); 	}
	
	else 	if ( spell == 'flame_of_dawn'  						) 	{ 	nam = GetLocStringByKeyExt( "spells_meteor_fire_blade" ); 		}
	
	else 	if ( spell == 'blade_of_ulacile'  					) 	{ 	nam = GetLocStringByKeyExt( "spells_ulacile_blade_spell" ); 	}
	
	else 	if ( spell == 'blade_of_winter'  					) 	{ 	nam = GetLocStringByKeyExt( "spells_meteor_frost_blade" ); 		}
	
	else 	if ( spell == 'poison_blade'  						) 	{ 	nam = GetLocStringByKeyExt( "spells_great_swamp_blade" ); 		}
	
	else 	if ( spell == 'ice_blade'  							) 	{ 	nam = GetLocStringByKeyExt( "spells_iceblast_blade" ); 			}
	
	else 	if ( spell == 'hook_spell'  						) 	{ 	nam = GetLocStringByKeyExt( "spells_hook_spell" ); 				}
	
	else 	if ( spell == 'hitokiri'  							) 	{ 	nam = GetLocStringByKeyExt( "spells_hitokiri_spell" ); 			}
	
	else 	if ( spell == 'fireflies'  							) 	{ 	nam = GetLocStringByKeyExt( "spells_fire_gnosis_fireflies" ); 	}
	
	else 	if ( spell == 'vampiric_flame'  							) 	{ 	nam = GetLocStringByKeyExt( "spells_vampiric_flame_blade" ); 	}
	
	else 
	{ 
		found = false; 
	}
	
	return found;
}


function MagicNumberToSpell_part1( n : int, out item : name, out sign : string, out spell : name ) : bool
{
	var found		: bool;
	
	found = true;

			if ( n == 1  ) 	{ 	item = 'neverwinter_tome'; 			sign = "Yrden"	; spell = 'winter_souls_tornado';		}
	else 	if ( n == 2  ) 	{ 	item = 'neverwinter_tome'; 			sign = "Quen"	; spell = 'winter_souls_shield'; 		}
	else	if ( n == 3  ) 	{ 	item = 'neverwinter_tome'; 			sign = "Igni"	; spell = 'winter_souls_stream'; 		}
	else	if ( n == 4  ) 	{ 	item = 'neverwinter_tome'; 			sign = "Axii"	; spell = 'winter_souls_cone';  		}
	else	if ( n == 5  ) 	{ 	item = 'neverwinter_tome'; 			sign = "Aard"	; spell = 'winter_souls_blast';  		}
															
	else 	if ( n == 6  ) 	{ 	item = 'meteorfire_tome'; 			sign = "none"	; spell = 'meteor_fire';				}
										
	else	if ( n == 7  ) 	{ 	item = 'meteorice_tome'; 			sign = "none"	; spell = 'meteor_frost';				}
										
	else	if ( n == 8  ) 	{ 	item = 'iceblast_tome'; 			sign = "none"	; spell = 'iceblast';					}
										
	else	if ( n == 9  ) 	{ 	item = 'fire2_tome'; 				sign = "Yrden"	; spell = 'fire_vortex';  				}
	else	if ( n == 10 ) 	{ 	item = 'fire2_tome'; 				sign = "Quen"	; spell = 'quileg_shield'; 				}
	else 	if ( n == 11 ) 	{ 	item = 'fire2_tome'; 				sign = "Igni"	; spell = 'quileg_stream'; 				}
	else	if ( n == 12 ) 	{ 	item = 'fire2_tome'; 				sign = "Axii"	; spell = 'quileg_meteors';				}
	else	if ( n == 13 ) 	{ 	item = 'fire2_tome'; 				sign = "Aard"	; spell = 'quileg_blast';  				}
										
	else	if ( n == 14 ) 	{ 	item = 'gwin_tome'; 				sign = "Yrden"	; spell = 'old_gods_storm';  			}
	else	if ( n == 15 ) 	{ 	item = 'gwin_tome'; 				sign = "Igni"	; spell = 'old_gods_stream';  			}
	else 	if ( n == 16 ) 	{ 	item = 'gwin_tome'; 				sign = "Axii"	; spell = 'sunspear';  					}
	else	if ( n == 17 ) 	{ 	item = 'gwin_tome'; 				sign = "Aard"	; spell = 'electric_blast';  			}
										
										
	else	if ( n == 18 ) 	{ 	item = 'vampire_tome'; 				sign = "Yrden"	; spell = 'blood_moon_trap';			}
	else	if ( n == 19 ) 	{ 	item = 'vampire_tome'; 				sign = "Igni"	; spell = 'valerie_stream';  			}
	else	if ( n == 20 ) 	{ 	item = 'vampire_tome'; 				sign = "Axii"	; spell = 'valerie_devour';  			}
	else	if ( n == 21 ) 	{ 	item = 'vampire_tome'; 				sign = "Aard"	; spell = 'blood_cone'; 				}
										
	else	if ( n == 22 ) 	{ 	item = 'assassin_tome'; 			sign = "Yrden"	; spell = 'assassin_tornado';  			}
	else	if ( n == 23 ) 	{ 	item = 'assassin_tome'; 			sign = "Quen"	; spell = 'assassin_bless'; 			}
	else	if ( n == 24 ) 	{ 	item = 'assassin_tome'; 			sign = "Axii"	; spell = 'assassin_curse';  			}
										
	else	if ( n == 25 ) 	{ 	item = 'aardslow_tome'; 			sign = "none"	; spell = 'storm_slow';  				}
										
	else	if ( n == 26 ) 	{ 	item = 'invisible_tome'; 			sign = "none"	; spell = 'invisibility_spell';  		}
										
	else	if ( n == 27 ) 	{ 	item = 'black_tome'; 				sign = "Yrden"	; spell = 'black_fire_trap'; 			}
	else	if ( n == 28 ) 	{ 	item = 'black_tome'; 				sign = "Quen"	; spell = 'black_fire_shield';  		}
	else	if ( n == 29 ) 	{ 	item = 'black_tome'; 				sign = "Igni"	; spell = 'black_fire_stream';  		}
	else	if ( n == 30 ) 	{ 	item = 'black_tome'; 				sign = "Axii"	; spell = 'black_fire_projectile';  	}
	else	if ( n == 31 ) 	{ 	item = 'black_tome'; 				sign = "Aard"	; spell = 'black_fire_cone';  			}
										
	else	if ( n == 32 ) 	{ 	item = 'fireyrden_tome'; 			sign = "Yrden"	; spell = 'fire_gnosis_trap';  			}
	else	if ( n == 33 ) 	{ 	item = 'fireyrden_tome'; 			sign = "Igni"	; spell = 'fire_gnosis_stream';  		}
	else	if ( n == 34 ) 	{ 	item = 'fireyrden_tome'; 			sign = "Axii"	; spell = 'fire_gnosis_fireball';  		}
	else	if ( n == 35 ) 	{ 	item = 'fireyrden_tome'; 			sign = "Aard"	; spell = 'fire_gnosis_cone';  			}
										
	else	if ( n == 36 ) 	{ 	item = 'permafrost_tome'; 			sign = "Yrden"	; spell = 'permafrost_trap';  			}
	else	if ( n == 37 ) 	{ 	item = 'permafrost_tome'; 			sign = "Axii"	; spell = 'permafrost_spear'; 			}
	else	if ( n == 38 ) 	{ 	item = 'permafrost_tome'; 			sign = "Aard"	; spell = 'permafrost_cone';  			}
										
	else	if ( n == 39 ) 	{ 	item = 'necro_tome'; 				sign = "Yrden"	; spell = 'stone_golem';  				}
	else	if ( n == 40 ) 	{ 	item = 'necro_tome'; 				sign = "Igni"	; spell = 'stone_line';  				}
	else	if ( n == 41 ) 	{ 	item = 'necro_tome'; 				sign = "Axii"	; spell = 'stone_projectile';  			}
	else	if ( n == 42 ) 	{ 	item = 'necro_tome'; 				sign = "Aard"	; spell = 'stone_area';  				}
										
	else	if ( n == 43 ) 	{ 	item = 'igolem_tome'; 				sign = "Yrden"	; spell = 'ice_golem'; 					}
	else	if ( n == 44 ) 	{ 	item = 'igolem_tome'; 				sign = "Igni"	; spell = 'ice_line';  					}
	else	if ( n == 45 ) 	{ 	item = 'igolem_tome'; 				sign = "Axii"	; spell = 'iceentity_projectile';  		}
	else	if ( n == 46 ) 	{ 	item = 'igolem_tome'; 				sign = "Aard"	; spell = 'ice_area';  					}
										
	else	if ( n == 47 ) 	{ 	item = 'fgolem_tome'; 				sign = "Yrden"	; spell = 'fire_golem'; 				}
	else	if ( n == 48 ) 	{ 	item = 'fgolem_tome'; 				sign = "Igni"	; spell = 'fire_line';  				}
	else	if ( n == 49 ) 	{ 	item = 'fgolem_tome'; 				sign = "Axii"	; spell = 'fireentity_projectile';  	}
	else	if ( n == 50 ) 	{ 	item = 'fgolem_tome'; 				sign = "Aard"	; spell = 'fire_area';  				}
	
	else 
	{ 
		found = false; 
	}
	
	return found;
}
	
function MagicNumberToSpell_part2( n : int, out item : name, out sign : string, out spell : name ) : bool
{
	var found		: bool;
	
	found = true;
	
			if ( n == 51 ) 	{ 	item = 'poisonyrden_tome'; 			sign = "Yrden"	; spell = 'great_swamp_trap'; 			}
	else 	if ( n == 52 ) 	{ 	item = 'poisonyrden_tome'; 			sign = "Igni"	; spell = 'great_swamp_stream'; 		}
	else	if ( n == 53 ) 	{ 	item = 'poisonyrden_tome'; 			sign = "Axii"	; spell = 'great_swamp_venom';  		}
	else	if ( n == 54 ) 	{ 	item = 'poisonyrden_tome'; 			sign = "Aard"	; spell = 'great_swamp_cone';  			}
	
	else	if ( n == 55 ) 	{ 	item = 'elaxii_tome'; 				sign = "Yrden"	; spell = 'energy_circle';  			}
	else	if ( n == 56 ) 	{ 	item = 'elaxii_tome'; 				sign = "Quen"	; spell = 'energy_shield';  			}
	else 	if ( n == 57 ) 	{ 	item = 'elaxii_tome'; 				sign = "Igni"	; spell = 'energy_stream';  			}
	else	if ( n == 58 ) 	{ 	item = 'elaxii_tome'; 				sign = "Axii"	; spell = 'energy_lightning';  			}
	else	if ( n == 59 ) 	{ 	item = 'elaxii_tome'; 				sign = "Aard"	; spell = 'energy_cone';  				}
	
	else	if ( n == 60 ) 	{ 	item = 'witch_tome'; 				sign = "Yrden"	; spell = 'black_panther';  			}
	else	if ( n == 61 ) 	{ 	item = 'witch_tome'; 				sign = "Axii"	; spell = 'witch_root';  				}
	else	if ( n == 62 ) 	{ 	item = 'witch_tome'; 				sign = "Aard"	; spell = 'rootstrain';  				}
	
	else	if ( n == 63 ) 	{ 	item = 'slow_tome'; 				sign = "Yrden"	; spell = 'arena_of_dancers'; 			}
	
	else	if ( n == 64 ) 	{ 	item = 'ghost_tome'; 				sign = "Yrden"	; spell = 'torn_veil';  				}
	else	if ( n == 65 ) 	{ 	item = 'ghost_tome'; 				sign = "Quen"	; spell = 'abyss_watcher';  			}
	else	if ( n == 66 ) 	{ 	item = 'ghost_tome'; 				sign = "Aard"	; spell = 'grave_flame';  				}
	
	else	if ( n == 67 ) 	{ 	item = 'teleport_tome'; 			sign = "Aard"	; spell = 'transference_spell';  		}
	
	else	if ( n == 68 ) 	{ 	item = 'weight_tome'; 				sign = "none"	; spell = 'carry_spell'; 				}
	
	else	if ( n == 69 ) 	{ 	item = 'sword_tome'; 				sign = "none"	; spell = 'lukatiel_sword'; 			}
	
	else	if ( n == 70 ) 	{ 	item = 'teleport_tome'; 			sign = "none"	; spell = 'space_distort_spell'; 		}
	
	else	if ( n == 71 ) 	{ 	item = 'slow_tome'; 				sign = "none"	; spell = 'death_from_behind'; 			}
	
	else	if ( n == 72 ) 	{ 	item = 'slow_tome'; 				sign = "Igni"	; spell = 'moon_dagger'; 				}
	
	else	if ( n == 73 ) 	{ 	item = 'slow_tome'; 				sign = "Aard"	; spell = 'sand_pillars'; 				}
	
	else	if ( n == 74 ) 	{ 	item = 'permafrost_tome'; 			sign = "Igni"	; spell = 'permafrost_stream'; 			}
	
	else	if ( n == 75 ) 	{ 	item = 'weight_tome'; 				sign = "Igni"	; spell = 'light_source_spell'; 		}
	
	else	if ( n == 76 ) 	{ 	item = 'aardslow_tome'; 			sign = "Aard"	; spell = 'dead_time'; 					}
	
	else	if ( n == 77 ) 	{ 	item = 'slow_tome'; 				sign = "Axii"	; spell = 'ardat_bow'; 					}
	
	else	if ( n == 78 ) 	{ 	item = 'vampire_tome'; 				sign = "Quen"	; spell = 'pure_existence'; 			}
	
	else	if ( n == 79 ) 	{ 	item = 'assassin_tome'; 			sign = "Igni"	; spell = 'assassin_execution'; 		}
	
	else	if ( n == 80 ) 	{ 	item = 'assassin_tome'; 			sign = "Aard"	; spell = 'assassin_chain'; 			}
	
	else	if ( n == 81 ) 	{ 	item = 'aardslow_tome'; 			sign = "Axii"	; spell = 'zeitgeist'; 					}
	
	else	if ( n == 82 ) 	{ 	item = 'teleport_tome'; 			sign = "Igni"	; spell = 'death_harbinger'; 			}
	
	else	if ( n == 83 ) 	{ 	item = 'gwin_tome'; 				sign = "Quen"	; spell = 'ardent'; 					}
	
	else	if ( n == 84 ) 	{ 	item = 'weight_tome'; 				sign = "Aard"	; spell = 'spells_seeker'; 				}
	
	else	if ( n == 85 ) 	{ 	item = 'permafrost_tome'; 			sign = "Quen"	; spell = 'hybernation'; 				}
	
	else	if ( n == 86 ) 	{ 	item = 'teleport_tome'; 			sign = "Yrden"	; spell = 'teleportation_spell'; 		}
	
	else	if ( n == 87 ) 	{ 	item = 'ghost_tome'; 				sign = "Axii"	; spell = 'exile'; 						}
	
	else	if ( n == 88 ) 	{ 	item = 'teleport_tome'; 			sign = "Axii"	; spell = 'theta_weapon'; 				}
	
	else	if ( n == 89 ) 	{ 	item = 'aardslow_tome'; 			sign = "Igni"	; spell = 'ephemeral_blades'; 			}
	
	else	if ( n == 90 ) 	{ 	item = 'meteorfire_tome'; 			sign = "Igni"	; spell = 'flame_of_dawn'; 				}
	
	else	if ( n == 91 ) 	{ 	item = 'invisible_tome'; 			sign = "Igni"	; spell = 'blade_of_ulacile'; 			}
	
	else	if ( n == 92 ) 	{ 	item = 'meteorice_tome'; 			sign = "Igni"	; spell = 'blade_of_winter'; 			}
	
	else	if ( n == 93 ) 	{ 	item = 'poisonyrden_tome'; 			sign = "Quen"	; spell = 'poison_blade'; 				}
	
	else	if ( n == 94 ) 	{ 	item = 'iceblast_tome'; 			sign = "Igni"	; spell = 'ice_blade'; 					}
	
	else	if ( n == 95 ) 	{ 	item = 'invisible_tome'; 			sign = "Aard"	; spell = 'hook_spell'; 				}
	
	else	if ( n == 96 ) 	{ 	item = 'invisible_tome'; 			sign = "Axii"	; spell = 'hitokiri'; 					}
	
	else	if ( n == 97 ) 	{ 	item = 'fireyrden_tome'; 			sign = "Quen"	; spell = 'fireflies'; 					}
	
	else	if ( n == 98 ) 	{ 	item = 'vampire_tome'; 				sign = "Igni"	; spell = 'vampiric_flame'; 			}
	
	else 
	{ 
		found = false; 
	}
	
	return found;
}
	
	
function SpellToMagicNumber_part1( spell : name, out number : int ) : bool
{
	var found		: bool;
	
	found = true;
	
			if ( spell == 'winter_souls_tornado'  				) 	{ 	number = 1; 	}
	else 	if ( spell == 'winter_souls_shield'  				) 	{ 	number = 2; 	}
	else	if ( spell == 'winter_souls_stream' 				) 	{ 	number = 3; 	}
	else	if ( spell == 'winter_souls_cone'  					) 	{ 	number = 4; 	}
	else	if ( spell == 'winter_souls_blast'  				) 	{ 	number = 5; 	}
				
	else 	if ( spell == 'meteor_fire'  						) 	{ 	number = 6; 	}
			
	else	if ( spell == 'meteor_frost' 						) 	{ 	number = 7; 	}
			
	else	if ( spell == 'iceblast'  							) 	{ 	number = 8; 	}
		
	else	if ( spell == 'fire_vortex'  						) 	{ 	number = 9; 	}
	else	if ( spell == 'quileg_shield'  						) 	{ 	number = 10; 	}
	else	if ( spell == 'quileg_stream'  						) 	{ 	number = 11; 	}
	else	if ( spell == 'quileg_meteors'  					) 	{ 	number = 12; 	}
	else	if ( spell == 'quileg_blast'  						) 	{ 	number = 13; 	}
			
	else	if ( spell == 'old_gods_storm'  					) 	{ 	number = 14; 	}
	else	if ( spell == 'old_gods_stream'  					) 	{ 	number = 15; 	}
	else	if ( spell == 'sunspear'  							) 	{ 	number = 16; 	}
	else	if ( spell == 'electric_blast'  					) 	{ 	number = 17; 	}
			
	else	if ( spell == 'blood_moon_trap'  					) 	{ 	number = 18; 	}
	else	if ( spell == 'valerie_stream'  					) 	{ 	number = 19; 	}
	else	if ( spell == 'valerie_devour'  					) 	{ 	number = 20; 	}
	else	if ( spell == 'blood_cone'  						) 	{ 	number = 21; 	}
			
	else 	if ( spell == 'assassin_tornado'  					) 	{ 	number = 22; 	}
	else	if ( spell == 'assassin_bless' 						) 	{ 	number = 23; 	}
	else	if ( spell == 'assassin_curse'  					) 	{ 	number = 24; 	}
			
	else	if ( spell == 'storm_slow'  						) 	{ 	number = 25; 	}
			
	else 	if ( spell == 'invisibility_spell'  				) 	{ 	number = 26; 	}
	
	else	if ( spell == 'black_fire_trap' 					) 	{ 	number = 27; 	}
	else	if ( spell == 'black_fire_shield'  					) 	{ 	number = 28; 	}
	else	if ( spell == 'black_fire_stream'  					) 	{ 	number = 29; 	}
	else	if ( spell == 'black_fire_projectile'  				) 	{ 	number = 30; 	}
	else	if ( spell == 'black_fire_cone'  					) 	{ 	number = 31; 	}
			
	else	if ( spell == 'fire_gnosis_trap'  					) 	{ 	number = 32; 	}
	else	if ( spell == 'fire_gnosis_stream'  				) 	{ 	number = 33; 	}
	else	if ( spell == 'fire_gnosis_fireball'  				) 	{ 	number = 34; 	}
	else	if ( spell == 'fire_gnosis_cone'  					) 	{ 	number = 35; 	}
		
	else	if ( spell == 'permafrost_trap'  					) 	{ 	number = 36; 	}
	else	if ( spell == 'permafrost_spear'  					) 	{ 	number = 37; 	}
	else	if ( spell == 'permafrost_cone'  					) 	{ 	number = 38; 	}
			
	else	if ( spell == 'stone_golem'  						) 	{ 	number = 39; 	}
	else	if ( spell == 'stone_line'  						) 	{ 	number = 40; 	}
	else	if ( spell == 'stone_projectile'  					) 	{ 	number = 41; 	}
	else 	if ( spell == 'stone_area'  						) 	{ 	number = 42; 	}
			
	else	if ( spell == 'ice_golem' 							) 	{ 	number = 43; 	}
	else	if ( spell == 'ice_line'  							) 	{ 	number = 44; 	}
	else	if ( spell == 'iceentity_projectile'  				) 	{ 	number = 45; 	}
	else 	if ( spell == 'ice_area'  							) 	{ 	number = 46; 	}
			
	else	if ( spell == 'fire_golem' 							) 	{ 	number = 47; 	}
	else	if ( spell == 'fire_line'  							) 	{ 	number = 48; 	}
	else	if ( spell == 'fireentity_projectile'  				) 	{ 	number = 49; 	}
	else	if ( spell == 'fire_area'  							) 	{ 	number = 50; 	} // MEMORY NEAR EXHAUSTING

	else 
	{ 
		found = false; 
	}
	
	return found;
}

function SpellToMagicNumber_part2( spell : name, out number : int ) : bool
{
	var found		: bool;
	
	found = true;

			if ( spell == 'great_swamp_trap'  					) 	{ 	number = 51; 	}
	else	if ( spell == 'great_swamp_stream'  				) 	{ 	number = 52; 	}
	else	if ( spell == 'great_swamp_venom'  					) 	{ 	number = 53; 	}
	else	if ( spell == 'great_swamp_cone'  					) 	{ 	number = 54; 	}
		
	else	if ( spell == 'energy_circle'  						) 	{ 	number = 55; 	}
	else	if ( spell == 'energy_shield'  						) 	{ 	number = 56; 	}
	else	if ( spell == 'energy_stream'  						) 	{ 	number = 57; 	}
	else	if ( spell == 'energy_lightning'  					) 	{ 	number = 58; 	}
	else	if ( spell == 'energy_cone'  						) 	{ 	number = 59; 	}
		
	else	if ( spell == 'black_panther'  						) 	{ 	number = 60; 	}
	else	if ( spell == 'witch_root'  						) 	{ 	number = 61; 	}
	else 	if ( spell == 'rootstrain'  						) 	{ 	number = 62; 	}
		
	else	if ( spell == 'arena_of_dancers' 					) 	{ 	number = 63; 	}
		
	else	if ( spell == 'torn_veil'  							) 	{ 	number = 64; 	}
	else	if ( spell == 'abyss_watcher'  						) 	{ 	number = 65; 	}
	else 	if ( spell == 'grave_flame'  						) 	{ 	number = 66; 	} 
		
	else 	if ( spell == 'transference_spell'  				) 	{ 	number = 67; 	} 
		
	else 	if ( spell == 'carry_spell'  						) 	{ 	number = 68; 	} 
	
	else 	if ( spell == 'lukatiel_sword'  					) 	{ 	number = 69; 	} 
	
	else 	if ( spell == 'space_distort_spell'  				) 	{ 	number = 70; 	} 
	
	else 	if ( spell == 'death_from_behind'  					) 	{ 	number = 71; 	} 
	
	else 	if ( spell == 'moon_dagger'  						) 	{ 	number = 72; 	} 
	
	else 	if ( spell == 'sand_pillars'  						) 	{ 	number = 73; 	} 
	
	else 	if ( spell == 'permafrost_stream'  					) 	{ 	number = 74; 	} 
	
	else 	if ( spell == 'light_source_spell'  				) 	{ 	number = 75; 	} 
	
	else 	if ( spell == 'dead_time'  							) 	{ 	number = 76; 	} 
	
	else 	if ( spell == 'ardat_bow'  							) 	{ 	number = 77; 	} 
	
	else 	if ( spell == 'pure_existence'  					) 	{ 	number = 78; 	} 
	
	else 	if ( spell == 'assassin_execution'  				) 	{ 	number = 79; 	} 
	
	else 	if ( spell == 'assassin_chain'  					) 	{ 	number = 80; 	} 
	
	else 	if ( spell == 'zeitgeist'  							) 	{ 	number = 81; 	} 

	else 	if ( spell == 'death_harbinger'  					) 	{ 	number = 82; 	} 
	
	else 	if ( spell == 'ardent'  							) 	{ 	number = 83; 	} 
	
	else 	if ( spell == 'spells_seeker'  						) 	{ 	number = 84; 	} 
	
	else 	if ( spell == 'hybernation'  						) 	{ 	number = 85; 	}

	else 	if ( spell == 'teleportation_spell'  				) 	{ 	number = 86; 	}
	
	else 	if ( spell == 'exile'  								) 	{ 	number = 87; 	}
	
	else 	if ( spell == 'theta_weapon'  						) 	{ 	number = 88; 	}
	
	else 	if ( spell == 'ephemeral_blades'  					) 	{ 	number = 89; 	}
	
	else 	if ( spell == 'flame_of_dawn'  						) 	{ 	number = 90; 	}
	
	else 	if ( spell == 'blade_of_ulacile'  					) 	{ 	number = 91; 	}
	
	else 	if ( spell == 'blade_of_winter'  					) 	{ 	number = 92; 	}
	
	else 	if ( spell == 'poison_blade'  						) 	{ 	number = 93; 	}
	
	else 	if ( spell == 'ice_blade'  							) 	{ 	number = 94; 	}
	
	else	if ( spell == 'hook_spell' 							) 	{ 	number = 95;	}
	
	else	if ( spell == 'hitokiri' 							) 	{ 	number = 96;	}
	
	else	if ( spell == 'fireflies' 							) 	{ 	number = 97;	}
	
	else	if ( spell == 'vampiric_flame' 							) 	{ 	number = 98;	}
	
	else 
	{ 
		found = false; 
	}
	
	return found;
}


function GetSpellNumber( hold : bool ) : int
{
	var number					: int;
	var sign					: string;
	var sign_h					: string;
	var signtype 				: ESignType;

	signtype = GetWitcherPlayer().GetEquippedSign();
	sign = SignEnumToString(signtype);
	
	if ( !hold )
	{
		number = FactsQuerySum( sign );
	}
	else
	{
		sign_h = sign + "Hold";
		number = FactsQuerySum( sign_h );
	}
	
	
	return number;
}

	
function MemorizeBookSpell( spell : name )
{
	var sign								: string;
	var sign_h								: string;
	var fact								: string;
	var text								: string;
	var spellstr							: string;
	var item								: name;
	var itemstr								: string;
	var signstr								: string;
	var res, res1, res2, res3, hold			: bool;
	var signtype 							: ESignType;
	var number 								: int;
	var item_tmp							: name;
	var sign_tmp							: string;

	hold = false;

	signtype = GetMagicVigil().custom_sigh_type;
	sign = SignEnumToString(signtype);
	
	switch( signtype )
	{
		case ST_Aard:		signstr = GetLocStringByKeyExt( "skill_name_magic_1" ); break;
		case ST_Igni:		signstr = GetLocStringByKeyExt( "skill_name_magic_2" ); break;
		case ST_Yrden:		signstr = GetLocStringByKeyExt( "skill_name_magic_3" ); break;
		case ST_Quen:		signstr = GetLocStringByKeyExt( "skill_name_magic_4" ); break;
		case ST_Axii:		signstr = GetLocStringByKeyExt( "skill_name_magic_5" ); break;
		default : signstr = "";
	}
	
	
	
	if ( GetSpecialPowerPlaceSpells().hold_cast )
	{
		hold = true;
	}
	
	
	/*
	text += ". debug__number - ";
	res2 = SpellToMagicNumber_part1( spell, number );
	if ( !res2 ) { SpellToMagicNumber_part2( spell, number ); }
	
	text += number;
	
	text += ". debug__info - ";
	res3 = MagicNumberToSpell_part1( number, item, sign );
	if ( !res3 ) { MagicNumberToSpell_part2( number, item, sign ); }
	
	itemstr = NameToString( item );
	text += itemstr;
	text += ", ";
	
	text += sign;
	*/
	
	fact = "CustomSpellBook_";
	fact += sign;
	if ( hold )
	{
		fact += "_Hold";
	}
	
	text += "<br/>";
	text += "Fact: ";
	text += "<br/>";
	text += fact;
	
	res1 = MagicSpellToName_part1( spell, spellstr );
	if ( !res1 ) { MagicSpellToName_part2( spell, spellstr ); }
	text += "<br/>";
	text += "Spell: ";
	text += spellstr;
	
	res2 = SpellToMagicNumber_part1( spell, number );
	if ( !res2 ) { SpellToMagicNumber_part2( spell, number ); }
	text += "<br/>";
	text += "Number: ";
	text += number;
	
	res = MagicNumberToSpell_part1( number, item_tmp, sign_tmp, spell );
	if ( !res ) { MagicNumberToSpell_part2( number, item_tmp, sign_tmp, spell ); }
	text += "<br/>";
	text += "Spell from Number: ";
	text += NameToString( spell );
				
	res2 = MagicSpellToName_part1( spell, spellstr );
	if ( !res2 ) { MagicSpellToName_part2( spell, spellstr ); }
	text += "<br/>";
	text += "Spell Name from Spell: ";
	text += spellstr;
	
	
	if ( number !=0 )
	{
		FactsSet( fact, number, -1 );
		
		thePlayer.SoundEvent("gui_character_add_skill");
		
		GetSpecialPowerPlaceSpells().show_custom_spell_list();
	}
	//theGame.GetGuiManager().ShowNotification( text );
	
	
}

function GetCustomBookSpell( signtype : ESignType, out item : name, out sign : string ) : bool
{
	var number 		: int;
	var spell 		: name;
	var found, res	: bool;

	found = false;

	switch( signtype )
	{
		case ST_Aard:		
			if ( FactsQuerySum("CustomSpellBook_Aard") >0 )	
			{ 
				number = FactsQuerySum("CustomSpellBook_Aard"); 		
				found = true;
			}
			break;
		
		case ST_Igni:		
			if ( FactsQuerySum("CustomSpellBook_Igni") >0 )	
			{ 
				number = FactsQuerySum("CustomSpellBook_Igni"); 		
				found = true;
			}
			break;
		
		case ST_Yrden:		
			if ( FactsQuerySum("CustomSpellBook_Yrden") >0 ) 	
			{ 
				number = FactsQuerySum("CustomSpellBook_Yrden"); 		
				found = true;
			}
			break;
		
		case ST_Quen:		
			if ( FactsQuerySum("CustomSpellBook_Quen") >0 )	
			{ 
				number = FactsQuerySum("CustomSpellBook_Quen"); 		
				found = true;
			}
			break;
		
		case ST_Axii:		
			if ( FactsQuerySum("CustomSpellBook_Axii") >0 )   
			{ 
				number = FactsQuerySum("CustomSpellBook_Axii"); 		
				found = true;
			}
			break;
		
		default : 
			found = false; 
			number = 0;
	}
	
	res = MagicNumberToSpell_part1( number, item, sign, spell );
	if ( !res ) { MagicNumberToSpell_part2( number, item, sign, spell ); }
	
	
	//return found;
	if ( GetMagicSpellsSpawner().fillingStates )
	{
		return GetWitcherPlayer().IsItemEquippedByName( 'safe_tome' ) && found;
	}
	
	return GetMagicVigil().magic_item_quickslot_name == 'safe_tome' && GetWitcherPlayer().IsItemEquippedByName( 'safe_tome' ) && found;
	
}	

function GetCustomBookSpellHold( signtype : ESignType, out item : name, out sign : string ) : bool
{
	var number 		: int;
	var spell 		: name;
	var found, res	: bool;

	found = false;

	switch( signtype )
	{
		case ST_Aard:		
			if ( FactsQuerySum("CustomSpellBook_Aard_Hold") >0 )	
			{ 
				number = FactsQuerySum("CustomSpellBook_Aard_Hold"); 		
				found = true;
			}
			break;
		
		case ST_Igni:		
			if ( FactsQuerySum("CustomSpellBook_Igni_Hold") >0 )	
			{ 
				number = FactsQuerySum("CustomSpellBook_Igni_Hold"); 		
				found = true;
			}
			break;
		
		case ST_Yrden:		
			if ( FactsQuerySum("CustomSpellBook_Yrden_Hold") >0 ) 	
			{ 
				number = FactsQuerySum("CustomSpellBook_Yrden_Hold"); 		
				found = true;
			}
			break;
		
		case ST_Quen:		
			if ( FactsQuerySum("CustomSpellBook_Quen_Hold") >0 )	
			{ 
				number = FactsQuerySum("CustomSpellBook_Quen_Hold"); 		
				found = true;
			}
			break;
		
		case ST_Axii:		
			if ( FactsQuerySum("CustomSpellBook_Axii_Hold") >0 )   
			{ 
				number = FactsQuerySum("CustomSpellBook_Axii_Hold"); 		
				found = true;
			}
			break;
		
		default : 
			found = false; 
			number = 0;
	}
	
	res = MagicNumberToSpell_part1( number, item, sign, spell );
	if ( !res ) { MagicNumberToSpell_part2( number, item, sign, spell ); }
	
	
	//return found;
	if ( GetMagicSpellsSpawner().fillingStates )
	{
		return GetWitcherPlayer().IsItemEquippedByName( 'safe_tome' ) && found;
	}
	
	return GetMagicVigil().magic_item_quickslot_name == 'safe_tome' && GetWitcherPlayer().IsItemEquippedByName( 'safe_tome' ) && found;
	
}	

statemachine class SpellsSpecialPowerPlace extends CGameplayEntity
{
	var effect 						: name;
	var hold_cast					: bool;
	var customtooltip				: bool;
	var overlayPopupRef  			: CR4OverlayPopup;
	var messageSpellscustom 		: W3TutorialPopupData;
	var envid 						: int; 
	var environment 				: CEnvironmentDefinition;
	var exceptions					: array<EInputActionBlock>;
	
	event OnSpawned( spawnData : SEntitySpawnData )
	{
		SetHideInGame( true );
	
		exceptions.PushBack(	EIAB_OpenInventory			);
		exceptions.PushBack(	EIAB_OpenCharacterPanel		);
		exceptions.PushBack(	EIAB_OpenJournal				);
		exceptions.PushBack(	EIAB_RadialMenu				);
		exceptions.PushBack(	EIAB_QuickSlots				);	// NEXTGEN
		exceptions.PushBack( EIAB_RunAndSprint 				);
		exceptions.PushBack( EIAB_Sprint		 	);
		
		PlayEffect('success_new');
		StopEffect('success_new');
	
		if ( !theSound.SoundIsBankLoaded("magic_power_places.bnk") )
		{
			theSound.SoundLoadBank( "magic_power_places.bnk", false );
		}
		if ( !theSound.SoundIsBankLoaded("gui.bnk") )
		{
			theSound.SoundLoadBank( "gui.bnk", false );
		}
	
		effect = 'yrden';
		GetMagicVigil().set_custom_book( true );
		GetMagicVigil().set_custom_sign_type( ST_Yrden );
		
		if( !thePlayer.inv.HasItem('safe_tome') && !GetWitcherPlayer().GetHorseManager().GetInventoryComponent().HasItem('safe_tome') )
		thePlayer.inv.AddAnItem('safe_tome', 1);
		
		hold_cast = false;
		
		VoidProcess( true );
	}
	
	function VoidProcess( begin : bool )
	{
		if ( begin )
		{
			environment = (CEnvironmentDefinition)LoadResource( "environment\definitions\skellige\env_bies_hypnotize.env", true );
			envid = ActivateEnvironmentDefinition( environment, 2002, 1, 1.f );
			theGame.SetEnvironmentID(envid);
			
			thePlayer.BlockAllActions('void_book_process', true, exceptions );
			thePlayer.OnEquipMeleeWeapon(PW_None, true);
			thePlayer.SetTemporaryAttitudeGroup( 'geralt_friendly', AGP_Scenes);
			
			
			SoundEvent("magic_yennefer_q310_spell_01");
			SoundEvent("magic_yennefer_q310_spell_01");
			
			GotoState('SpellsSpecialPowerPlaceProcess');
		}
		else
		{
			DeactivateEnvironment( envid, 1 );
			thePlayer.BlockAllActions('void_book_process', false );
			thePlayer.ResetTemporaryAttitudeGroup( AGP_Scenes );
			
			thePlayer.PlayerStopAction( PEA_Meditation );
		}
	}
	
	function CustomSpellHorseKey()
	{
		if ( hold_cast )
		{
			set_hold_cast( false );
		}
		else
		{
			set_hold_cast( true );
		}
		show_custom_spell_list();
	}
	
	function CustomSpellFocusKey()
	{
		if ( !messageSpellscustom )
		{
			show_custom_spell_list();
		}
		else
		{
			hide_custom_spell_list();
		}
	}
	
	function CustomSpellCameraLockKey()
	{
		change_custom_place_power_sign();
	}
	
	function set_hold_cast( value : bool )
	{
		hold_cast = value;
	}
	
	function show_custom_spell_list()
	{
		var text : string;
		
		customtooltip = true;
		
		GetCustomSpellList( true, text );
		
		messageSpellscustom = new W3TutorialPopupData in theGame;
		messageSpellscustom.managerRef = theGame.GetTutorialSystem();
		messageSpellscustom.scriptTag = 'aaa';
		messageSpellscustom.duration = -1;
		messageSpellscustom.autosize = false;
		messageSpellscustom.canBeShownInMenus = false;
		messageSpellscustom.posX = 0.70;
		messageSpellscustom.posY = -0.07;
		messageSpellscustom.messageText = text;
		theGame.RequestPopup( 'TutorialPopup',  messageSpellscustom );
		
		thePlayer.SoundEvent("gui_global_change_tab");
	}
	function hide_custom_spell_list()
	{
		if ( messageSpellscustom )
		{
			thePlayer.SoundEvent("gui_global_change_tab");
			messageSpellscustom.CloseTutorialPopup();
		}
	}
	
	function IgniHit()
	{
		hide_custom_spell_list();
		GetMagicVigil().set_custom_book( false );
		GetMagicVigil().set_custom_sign_type( ST_None );
	
		DestroyAllEffects();
		VoidProcess( false );
		
		//PlayEffect('success');
		//StopEffect('success');
		PlayEffect('success_new_end');
		SoundEvent("magic_vfx_power_places_success_igni");
		
		SetHideInGame( true );
		DestroyAfter(1);
		//AddTimer( 'teleportTimer', 0.1 );
	}
	
	timer function teleportTimer(deltaTime : float, id : int) 
	{
		Teleport( GetWorldPosition() + Vector( 0, 0, -10 ) );
		RemoveTag('special_place_of_power_spells');
		GotoState('SpellsSpecialPowerPlaceEmpty');
		DestroyAfter(5);
		// CStaticMeshComponent
	}
	
	function AardHit()
	{
		FactsRemove("CustomSpellBook_Aard");	
		FactsRemove("CustomSpellBook_Aard_Hold");	
		
		FactsRemove("CustomSpellBook_Igni");
		FactsRemove("CustomSpellBook_Igni_Hold");	
		
		FactsRemove("CustomSpellBook_Yrden");	
		FactsRemove("CustomSpellBook_Yrden_Hold");
		
		FactsRemove("CustomSpellBook_Quen");	
		FactsRemove("CustomSpellBook_Quen_Hold");
		
		FactsRemove("CustomSpellBook_Axii");   
		FactsRemove("CustomSpellBook_Axii_Hold");  
		
		show_custom_spell_list();
	}
	
	function change_custom_place_power_sign()
	{
		StopEffect( effect );
				if ( effect == 'yrden') 	{ effect = 'quen'; 		GetMagicVigil().set_custom_sign_type( ST_Quen 	); 	}
		else 	if ( effect == 'quen' )  	{ effect = 'igni'; 		GetMagicVigil().set_custom_sign_type( ST_Igni 	);	}
		else 	if ( effect == 'igni' )  	{ effect = 'axii'; 		GetMagicVigil().set_custom_sign_type( ST_Axii 	);	}
		else 	if ( effect == 'axii' )  	{ effect = 'aard'; 		GetMagicVigil().set_custom_sign_type( ST_Aard 	);	}
		else 	if ( effect == 'aard' )  	{ effect = 'yrden';		GetMagicVigil().set_custom_sign_type( ST_Yrden 	);	}
	
		PlayEffect( effect );
		show_custom_spell_list();
	}
	
	event OnDestroyed()
	{
	}
}
state SpellsSpecialPowerPlaceEmpty in SpellsSpecialPowerPlace
{

}
state SpellsSpecialPowerPlaceProcess in SpellsSpecialPowerPlace
{
	event OnEnterState( prevStateName : name )
	{
		SpellsSpecialPowerPlaceProcessFunc();
	}

	entry function SpellsSpecialPowerPlaceProcessFunc()
	{
		Sleep( 0.7 );
		
		thePlayer.PlayerStartAction( PEA_Meditation );
		
		parent.SetHideInGame( false );
		
		parent.PlayEffect( parent.effect );
		parent.PlayEffect('main');
		
		parent.show_custom_spell_list();
	
		while ( true )
		{
			if ( theInput.IsActionJustPressed( 'Focus' ) )
			{
				parent.CustomSpellFocusKey();
			}
			if ( theInput.IsActionJustPressed( 'SpawnHorse' ) )
			{
				parent.CustomSpellHorseKey();
			}
			if ( theInput.IsActionJustPressed( 'CameraLock' ) )
			{
				parent.CustomSpellCameraLockKey();
			}
			if ( theInput.IsActionJustPressed( 'CastSign' ) )
			{
				if ( thePlayer.GetEquippedSign() == ST_Igni )
				{
					parent.IgniHit();
				}
				if ( thePlayer.GetEquippedSign() == ST_Aard )
				{
					parent.AardHit();
				}
			}
			
			Sleep( 0.00001 );
		}
	}
}

function GetSpecialPowerPlaceSpells() : SpellsSpecialPowerPlace
{
	var place : SpellsSpecialPowerPlace;
	
	place = (SpellsSpecialPowerPlace)theGame.GetEntityByTag( 'special_place_of_power_spells' );
	return place;
}


function GetCustomSpellList( show_tip : bool, out text : string )
{
	var fontItemName						: string;
	var item_tmp							: name;
	var sign_tmp							: string;
	var spellname							: string;
	var number								: int;
	var spell								: name;
	var res, res2							: bool;
	var sign								: string;
	var signtype 							: ESignType;
	var action								: string;
	var signstr		                		: string;
	var press_color, hold_color				: string;
	var yrden_color, quen_color             : string;
	var igni_color, axii_color, aard_color	: string;
	var colorPressEnd, colorHoldEnd 		: string;
	var yrden_color_hold, quen_color_hold   : string;
	var igni_color_hold, axii_color_hold	: string;
	var aard_color_hold						: string;
	var yrden_color_press, quen_color_press : string;
	var igni_color_press, axii_color_press	: string;
	var aard_color_press					: string;
	var outKeys								: array<EInputKey>;
	
	press_color	= "<font color=\"#2e74ff\">";
	hold_color	= /*"<font color=\"#e3091d\">";*/ "<font color=\"#ca3517\">";
	yrden_color	= "<font color=\"#7c48a3\">";
	quen_color	= "<font color=\"#b4b858\">";
	igni_color	= "<font color=\"#cf5d00\">";
	axii_color	= "<font color=\"#4ea12b\">";
	aard_color	= "<font color=\"#2d86a1\">";
	
	colorPressEnd 	= ""; 
	colorHoldEnd 	= ""; 

	fontItemName = "<font size=\"26\" color=\"#005db0\">";
	
	if ( show_tip )
	{
		outKeys.Clear();
		text += "<font face=\"$BoldFont\">" + GetLocStringByKeyExt( "spells_custombook_tooltip_tooltip" ) + ":" + "</font>";
		text += "<br/>";
		theInput.GetCurrentKeysForAction('Focus',outKeys);
		text += " - " + GetLocStringByKeyExt( "ControlLayout_Focus" ) + " | " + GetIconForKey( outKeys[0] ) + " | ";
		text += " - ";
		text += "<br/>";
		
		outKeys.Clear();
		text += "<font face=\"$BoldFont\">" + GetLocStringByKeyExt( "spells_custombook_tooltip_change_sign_place" ) + ":" + "</font>";
		text += "<br/>";
		theInput.GetCurrentKeysForAction('CameraLock',outKeys);
		text += " - " + GetLocStringByKeyExt( "camera_lock" ) + " | " + GetIconForKey( outKeys[0] ) + " | ";
		text += " - ";
		text += "<br/>";
		
		outKeys.Clear();
		text += "<font face=\"$BoldFont\">" + GetLocStringByKeyExt( "spells_custombook_tooltip_change_sign" );
		text += " (" + GetLocStringByKeyExt( "spells_custombook_tooltip_change_press" ) + "/" + GetLocStringByKeyExt( "spells_custombook_tooltip_change_hold" ) + ")" + ":";
		text += "</font>";
		text += "<br/>";
		theInput.GetCurrentKeysForAction('SpawnHorse',outKeys);
		text += " - " + GetLocStringByKeyExt( "ControlLayout_SummonHorse" ) + " | " + GetIconForKey( outKeys[0] ) + " | ";
		text += " - ";
		text += "<br/>";
		
		outKeys.Clear();
		text += "<font face=\"$BoldFont\">" + GetLocStringByKeyExt( "spells_custombook_tooltip_igni" ) + ":" + "</font>";
		text += "<br/>";
		theInput.GetCurrentKeysForAction('CastSign',outKeys);
		text += " - " + GetLocStringByKeyExt( "skill_name_magic_2" ) + " " + GetIconForKey( outKeys[0] ) + " - ";
		text += "<br/>";
		
		outKeys.Clear();
		text += "<font face=\"$BoldFont\">" + GetLocStringByKeyExt( "spells_custombook_tooltip_aard" ) + ":" + "</font>";
		text += "<br/>";
		theInput.GetCurrentKeysForAction('CastSign',outKeys);
		text += " - " + GetLocStringByKeyExt( "skill_name_magic_1" ) + " " + GetIconForKey( outKeys[0] ) + " - ";
		
		text += "<br/>";
		text += "<br/>";
		
		text += GetLocStringByKeyExt( "spells_custombook_tooltip_use_spell" ) + ":";
		text += "<br/>";
				signtype = GetMagicVigil().custom_sigh_type;
				sign = SignEnumToString(signtype);
				switch( signtype )
				{
					case ST_Aard:		
						signstr = aard_color + 	GetLocStringByKeyExt( "skill_name_magic_1" ) + "</font>"; 
						if ( GetSpecialPowerPlaceSpells().hold_cast ) { aard_color_hold = aard_color; } else { aard_color_press = aard_color; }
						break;
					case ST_Igni:		
						signstr = igni_color + 	GetLocStringByKeyExt( "skill_name_magic_2" ) + "</font>"; 
						if ( GetSpecialPowerPlaceSpells().hold_cast ) { igni_color_hold = igni_color; } else { igni_color_press = igni_color; }
						break;
					case ST_Yrden:		
						signstr = yrden_color + GetLocStringByKeyExt( "skill_name_magic_3" ) + "</font>"; 
						if ( GetSpecialPowerPlaceSpells().hold_cast ) { yrden_color_hold = yrden_color; } else { yrden_color_press = yrden_color; }
						break;
					case ST_Quen:		
						signstr = quen_color + 	GetLocStringByKeyExt( "skill_name_magic_4" ) + "</font>"; 
						if ( GetSpecialPowerPlaceSpells().hold_cast ) { quen_color_hold = quen_color; } else { quen_color_press = quen_color; }
						break;
					case ST_Axii:		
						signstr = axii_color + 	GetLocStringByKeyExt( "skill_name_magic_5" ) + "</font>"; 
						if ( GetSpecialPowerPlaceSpells().hold_cast ) { axii_color_hold = axii_color; } else { axii_color_press = axii_color; }
						break;
					default : signstr = "";
				}
				
				if ( GetSpecialPowerPlaceSpells().hold_cast )
				{
					action = hold_color + GetLocStringByKeyExt( "spells_custombook_tooltip_change_hold" ) + "</font>";
					colorHoldEnd = "</font>";
				}
				else
				{
					action = press_color + GetLocStringByKeyExt( "spells_custombook_tooltip_change_press" ) + "</font>";
					colorPressEnd = "</font>"; 
				}
				
		text += "<font size=\"26\" face=\"$BoldFont\">" + signstr + " ( " + action + " )" + "</font>";
	
		text += "<br/>";
		text += "<br/>";
	}
	
	text += fontItemName + GetLocStringByKeyExt( "spells_void_book_spell" ) + "</font>";
	
	text += "<br/>";
	
	text += "<font face=\"$BoldFont\">" + GetLocStringByKeyExt( "spells_custombook_tooltip_cast_tip" ) + " ";
	if ( GetMagicVigil().filling_custom_spell_book )
	{
		if ( !GetSpecialPowerPlaceSpells().hold_cast )
		{
			text += "( " + press_color + GetLocStringByKeyExt( "spells_custombook_tooltip_change_press" ) + "</font>" + " )";
		}
		else
		{
			text += "( " + GetLocStringByKeyExt( "spells_custombook_tooltip_change_press" ) + " )";
		}
	}
	else
	{
		text += "(" + GetLocStringByKeyExt( "spells_custombook_tooltip_change_press" ) + ")";
	}
	text += ":" + "</font>";
	
		text += "<br/>" + yrden_color_press + GetLocStringByKeyExt( "skill_name_magic_3" ) + "	: ";
			if ( FactsQuerySum("CustomSpellBook_Yrden") >0 )	
			{ 	
				number = FactsQuerySum("CustomSpellBook_Yrden");	
				
				res = MagicNumberToSpell_part1( number, item_tmp, sign_tmp, spell );
				if ( !res ) { MagicNumberToSpell_part2( number, item_tmp, sign_tmp, spell ); }
				
				res2 = MagicSpellToName_part1( spell, spellname );
				if ( !res2 ) { MagicSpellToName_part2( spell, spellname ); }
				
				text += spellname; 
			}	
			text += colorPressEnd;
	
		text += "<br/>" + quen_color_press + GetLocStringByKeyExt( "skill_name_magic_4" ) + "	: ";
			if ( FactsQuerySum("CustomSpellBook_Quen") >0 )	
			{ 	
				number = FactsQuerySum("CustomSpellBook_Quen");	
				
				res = MagicNumberToSpell_part1( number, item_tmp, sign_tmp, spell );
				if ( !res ) { MagicNumberToSpell_part2( number, item_tmp, sign_tmp, spell ); }
				
				res2 = MagicSpellToName_part1( spell, spellname );
				if ( !res2 ) { MagicSpellToName_part2( spell, spellname ); }
				
				text += spellname; text += colorPressEnd;
			}	
			text += colorPressEnd;

		text += "<br/>" + igni_color_press + GetLocStringByKeyExt( "skill_name_magic_2" ) + "	: ";
			if ( FactsQuerySum("CustomSpellBook_Igni") >0 )	
			{ 	
				number = FactsQuerySum("CustomSpellBook_Igni");	
				
				res = MagicNumberToSpell_part1( number, item_tmp, sign_tmp, spell );
				if ( !res ) { MagicNumberToSpell_part2( number, item_tmp, sign_tmp, spell ); }
				
				res2 = MagicSpellToName_part1( spell, spellname );
				if ( !res2 ) { MagicSpellToName_part2( spell, spellname ); }
				
				text += spellname; text += colorPressEnd;
			}	
			text += colorPressEnd;

		text += "<br/>" + axii_color_press + GetLocStringByKeyExt( "skill_name_magic_5" ) + "	: ";
			if ( FactsQuerySum("CustomSpellBook_Axii") >0 )	
			{ 	
				number = FactsQuerySum("CustomSpellBook_Axii");	
				
				res = MagicNumberToSpell_part1( number, item_tmp, sign_tmp, spell );
				if ( !res ) { MagicNumberToSpell_part2( number, item_tmp, sign_tmp, spell ); }
				
				res2 = MagicSpellToName_part1( spell, spellname );
				if ( !res2 ) { MagicSpellToName_part2( spell, spellname ); }
				
				text += spellname; 
			}	
			text += colorPressEnd;

		text += "<br/>" + aard_color_press + GetLocStringByKeyExt( "skill_name_magic_1" ) + "	: ";
			if ( FactsQuerySum("CustomSpellBook_Aard") >0 )	
			{ 	
				number = FactsQuerySum("CustomSpellBook_Aard");	
				
				res = MagicNumberToSpell_part1( number, item_tmp, sign_tmp, spell );
				if ( !res ) { MagicNumberToSpell_part2( number, item_tmp, sign_tmp, spell ); }
				
				res2 = MagicSpellToName_part1( spell, spellname );
				if ( !res2 ) { MagicSpellToName_part2( spell, spellname ); }
				
				text += spellname; 
			}	
			text += colorPressEnd;
	
	text +="<br/><br/>";
	
	text += "<font face=\"$BoldFont\">" + GetLocStringByKeyExt( "spells_custombook_tooltip_cast_tip" ) + " ";
	if ( GetMagicVigil().filling_custom_spell_book )
	{
		if ( GetSpecialPowerPlaceSpells().hold_cast )
		{
			text += "( " + hold_color + GetLocStringByKeyExt( "spells_custombook_tooltip_change_hold" ) + "</font>" + " )";
		}
		else
		{
			text += "( " + GetLocStringByKeyExt( "spells_custombook_tooltip_change_hold" ) + " )";
		}
	}
	else
	{
		text += "(" + GetLocStringByKeyExt( "spells_custombook_tooltip_change_hold" ) + ")";
	}
	text += ":" + "</font>";
	
		text += "<br/>" + yrden_color_hold + GetLocStringByKeyExt( "skill_name_magic_3" ) + "	: ";
			if ( FactsQuerySum("CustomSpellBook_Yrden_Hold") >0 )	
			{ 	
				number = FactsQuerySum("CustomSpellBook_Yrden_Hold");	
				
				res = MagicNumberToSpell_part1( number, item_tmp, sign_tmp, spell );
				if ( !res ) { MagicNumberToSpell_part2( number, item_tmp, sign_tmp, spell ); }
				
				res2 = MagicSpellToName_part1( spell, spellname );
				if ( !res2 ) { MagicSpellToName_part2( spell, spellname ); }
				
				text += spellname;
			}
			text += colorHoldEnd;			
			
	
		text += "<br/>" + quen_color_hold + GetLocStringByKeyExt( "skill_name_magic_4" ) + "	: ";
			if ( FactsQuerySum("CustomSpellBook_Quen_Hold") >0 )	
			{ 	
				number = FactsQuerySum("CustomSpellBook_Quen_Hold");	
				
				res = MagicNumberToSpell_part1( number, item_tmp, sign_tmp, spell );
				if ( !res ) { MagicNumberToSpell_part2( number, item_tmp, sign_tmp, spell ); }
				
				res2 = MagicSpellToName_part1( spell, spellname );
				if ( !res2 ) { MagicSpellToName_part2( spell, spellname ); }
				
				text += spellname;
			}
			text += colorHoldEnd;			

		text += "<br/>" + igni_color_hold + GetLocStringByKeyExt( "skill_name_magic_2" ) + "	: ";
			if ( FactsQuerySum("CustomSpellBook_Igni_Hold") >0 )	
			{ 	
				number = FactsQuerySum("CustomSpellBook_Igni_Hold");	
				
				res = MagicNumberToSpell_part1( number, item_tmp, sign_tmp, spell );
				if ( !res ) { MagicNumberToSpell_part2( number, item_tmp, sign_tmp, spell ); }
				
				res2 = MagicSpellToName_part1( spell, spellname );
				if ( !res2 ) { MagicSpellToName_part2( spell, spellname ); }
				
				text += spellname;
			}
			text += colorHoldEnd;			

		text += "<br/>" + axii_color_hold + GetLocStringByKeyExt( "skill_name_magic_5" ) + "	: ";
			if ( FactsQuerySum("CustomSpellBook_Axii_Hold") >0 )	
			{ 	
				number = FactsQuerySum("CustomSpellBook_Axii_Hold");	
				
				res = MagicNumberToSpell_part1( number, item_tmp, sign_tmp, spell );
				if ( !res ) { MagicNumberToSpell_part2( number, item_tmp, sign_tmp, spell ); }
				
				res2 = MagicSpellToName_part1( spell, spellname );
				if ( !res2 ) { MagicSpellToName_part2( spell, spellname ); }
				
				text += spellname;
			}
			text += colorHoldEnd;			

		text += "<br/>" + aard_color_hold + GetLocStringByKeyExt( "skill_name_magic_1" ) + "	: ";
			if ( FactsQuerySum("CustomSpellBook_Aard_Hold") >0 )	
			{ 	
				number = FactsQuerySum("CustomSpellBook_Aard_Hold");	
				
				res = MagicNumberToSpell_part1( number, item_tmp, sign_tmp, spell );
				if ( !res ) { MagicNumberToSpell_part2( number, item_tmp, sign_tmp, spell ); }
				
				res2 = MagicSpellToName_part1( spell, spellname );
				if ( !res2 ) { MagicSpellToName_part2( spell, spellname ); }
				
				text += spellname;
			}
			text += colorHoldEnd;			
}


function custom_book_has_spell( check : name ) : bool
{
	var i					: int;
	var spell 				: name;
	var has_spell, res		: bool;
	var numbers				: array<int>;
	var item 				: name;
	var sign 				: string;
	var names				: array<name>;
	var text				: string;

	has_spell = false;
	
	names.Clear();
	numbers.Clear();

	if ( FactsQuerySum("CustomSpellBook_Aard") >0 )	
	{ 
		numbers.PushBack( FactsQuerySum("CustomSpellBook_Aard") ); 		
	}
	if ( FactsQuerySum("CustomSpellBook_Aard_Hold") >0 )	
	{ 
		numbers.PushBack( FactsQuerySum("CustomSpellBook_Aard_Hold") ); 		
	}
	if ( FactsQuerySum("CustomSpellBook_Igni") >0 )	
	{ 
		numbers.PushBack( FactsQuerySum("CustomSpellBook_Igni") ); 		
	}
	if ( FactsQuerySum("CustomSpellBook_Igni_Hold") >0 )	
	{ 
		numbers.PushBack( FactsQuerySum("CustomSpellBook_Igni_Hold") ); 		
	}
	if ( FactsQuerySum("CustomSpellBook_Yrden") >0 ) 	
	{ 
		numbers.PushBack( FactsQuerySum("CustomSpellBook_Yrden") ); 		
	}
	if ( FactsQuerySum("CustomSpellBook_Yrden_Hold") >0 ) 	
	{ 
		numbers.PushBack( FactsQuerySum("CustomSpellBook_Yrden_Hold") ); 		
	}
	if ( FactsQuerySum("CustomSpellBook_Quen") >0 )	
	{ 
		numbers.PushBack( FactsQuerySum("CustomSpellBook_Quen") ); 		
	}
	if ( FactsQuerySum("CustomSpellBook_Quen_Hold") >0 )	
	{ 
		numbers.PushBack( FactsQuerySum("CustomSpellBook_Quen_Hold") ); 		
	}
	if ( FactsQuerySum("CustomSpellBook_Axii") >0 )   
	{ 
		numbers.PushBack( FactsQuerySum("CustomSpellBook_Axii") ); 		
	}
	if ( FactsQuerySum("CustomSpellBook_Axii_Hold") >0 )   
	{ 
		numbers.PushBack( FactsQuerySum("CustomSpellBook_Axii_Hold") ); 		
	}
	
	for( i=0; i<numbers.Size(); i+=1 )
	{
		res = MagicNumberToSpell_part1( numbers[i], item, sign, spell );
		if ( !res ) { MagicNumberToSpell_part2( numbers[i], item, sign, spell ); }
		
		names.PushBack( spell );
		
		if ( check == spell )
		{
			has_spell = true;
		}
		
		text += "<br/>";
		text += spell;
	} 	
	
	return has_spell;
	
	//theGame.GetGuiManager().ShowNotification( text );
}	
