function pre_attack_function_spells( animEventName : name, animEventType : EAnimationEventType, data : CPreAttackEventData, animInfo : SAnimationEventAnimInfo  ) : CPreAttackEventData
{
	var returnData	 						: CPreAttackEventData;
	var weaponEntity						: CItemEntity;
	var range_name     					: name;
	var effect, effect_0, effect_1		: CEntity;
	var weapon								: CEntity;
	var weaponSlotMatrix 					: Matrix;
	var rightBladeEff						: bool;
	var leftBladeEff						: bool;
	var bothBladesEff						: bool;
	var customHand							: bool;
	var trailsTemplate					: CEntityTemplate;
	var tName, sb_trail					: name;
	
	returnData = data;
	GetMagicVigil().set_tempPreAttackAnimData( returnData );
	
	//theGame.witcherLog.AddMessage("<font size=\"40\">" + "RANGE NAME  = " + (string)data.rangeName + "</font>"  );
	
	if ( SPGetIceBlade_1() && animEventType == AET_DurationStart && GetMagicAddCombat().GetCurrentStateName() != 'Magic_AdditionalCombat_Spear' && !SPGetSpiritualBlade().specialAction )
	{
		SPGetIceBlade_1().SoundEvent("cmb_wildhunt_boss_weapon_swoosh");
	}

	
	if ( GetAssassinChain() )
	{
		if ( animEventType == AET_DurationEnd )
		{
			GetAssassinChain().set_attack_end( true );
		}
		else
		{
			GetAssassinChain().set_attack_end( false );
			/*
			if ( data.swingType == 0 )
			{
				theGame.GetGuiManager().ShowNotification( "0, AST_Horizontal" );
			}
			else if ( data.swingType == 1 )
			{
				theGame.GetGuiManager().ShowNotification( "1, AST_Vertical" );
			}
			else if ( data.swingType == 2 )
			{
				theGame.GetGuiManager().ShowNotification( "2, AST_DiagonalUp" );
			}
			else if ( data.swingType == 3 )
			{
				theGame.GetGuiManager().ShowNotification( "3, AST_DiagonalDown" );
			}
			else if ( data.swingType == 4 )
			{
				theGame.GetGuiManager().ShowNotification( "4, AST_Jab" );
			}
			*/
		}
		if ( animEventType == AET_DurationStart )
		{
			if ( !GetMagicVigil().is_inside_energy 
				&& !GetMagicVigil().is_inside_veil
				&& is_holding_sword_spells()
				&& thePlayer.GetCurrentStateName() != 'CombatFists'
				&& !thePlayer.HasBuff( EET_LukatielSword )
				)
			{
				GetAssassinChain().play_trail();
			}
		}
	}
	range_name = data.rangeName;
	//theGame.witcherLog.AddMessage("RANGE NAME  " + (string)range_name );
	
	if ( GetAssassinChain()
		&& !GetMagicVigil().is_inside_energy 
		&& !GetMagicVigil().is_inside_veil
		&& is_holding_sword_spells()
		&& thePlayer.GetCurrentStateName() != 'CombatFists'
		&& !thePlayer.HasBuff( EET_LukatielSword )
		)
	{
		range_name = 'runeword2_heavy';		
	}
	else
	if ( thePlayer.HasBuff( EET_AssassinBless ) 
		&& !((W3PlayerWitcher)thePlayer).HasRunewordActive('Runeword 2 _Stats')
		&& !GetMagicVigil().is_inside_energy 
		&& is_holding_sword_spells()
		&& thePlayer.GetCurrentStateName() != 'CombatFists'
		&& !GetMagicAddCombat().active
		)
	{
		if ( data.attackName == 'attack_heavy' || data.attackName == 'attack_heavy_special' )
		{
			range_name = 'runeword2_heavy';		
			weaponEntity = thePlayer.inv.GetItemEntityUnsafe(thePlayer.inv.GetItemFromSlot(data.weaponSlot));
			weaponEntity.PlayEffectSingle('heavy_trail_extended_fx');
		}
		else if ( data.attackName == 'attack_light' || data.attackName == 'attack_light_special' )
		{
			range_name = 'runeword2_light';		
			weaponEntity = thePlayer.inv.GetItemEntityUnsafe(thePlayer.inv.GetItemFromSlot(data.weaponSlot));
			weaponEntity.PlayEffectSingle('light_trail_extended_fx');
		}
	}
	
	
	if ( GetMagicVigil().is_inside_energy && is_holding_sword_spells() && !GetMagicAddCombat().active && !SPGetVampiricFlame_1() && !SPGetFlameOfDawn_1() && !SPGetUlacileBlade_1() && !SPGetWinterBlade_1() && !SPGetPoisonBlade_1() )
	{
		if ( data.attackName != 'attack_heavy_special' && data.attackName != 'attack_light_special' )
		{
			range_name = 'specialattacklight';
		}
		
		theGame.GetEntityByTag( 'energy_circle_lightning_sword' ).PlayEffect('sword_lightning');
	}
	else if ( GetMagicVigil().is_inside_veil 
			&& is_holding_sword_spells() 
			&& !GetMagicAddCombat().active 
			&& !SPGetFlameOfDawn_1() 
			&& !SPGetUlacileBlade_1() 
			&& !SPGetWinterBlade_1() 
			&& !SPGetPoisonBlade_1() 
			&& !SPGetSpiritualBlade().active
			&& !SPGetVampiricFlame_1() 
			)
	{
		theGame.GetEntityByTag( 'spells_veil_sword' ).PlayEffect('sword_veil_trail');
	}
	
	
	
	else if ( ( SPGetFlameOfDawn_1() || SPGetUlacileBlade_1() || SPGetWinterBlade_1() || SPGetPoisonBlade_1() || SPGetVampiricFlame_1() ) && is_holding_sword_spells() )
	{
		if ( !theGame.GetEntityByTag( 'sp_add_sword_trails' ) )
		{
			trailsTemplate = getQSSpawner().CommonSpells.add_sword_trails;
		
			if ( GetMagicAddCombat().active && GetMagicAddCombat().GetCurrentStateName() == 'Magic_AdditionalCombat_Blades' )
			{
				effect = (CEntity)theGame.CreateEntity(trailsTemplate, thePlayer.GetWorldPosition() );
				effect.CreateAttachment( GetMagicAddCombat().r_blade, , Vector( 0, 0, 1.0 ) );
				effect.AddTag('sp_add_sword_trails');
				
				effect = (CEntity)theGame.CreateEntity( trailsTemplate, thePlayer.GetWorldPosition() );
				effect.CreateAttachment( GetMagicAddCombat().l_bladeA, , Vector( 0, 0, 1.0 ) );
				effect.AddTag('sp_add_sword_trails');
				effect.AddTag('sp_add_sword_trails2');
			}
			else
			if ( GetMagicAddCombat().active && GetMagicAddCombat().GetCurrentStateName() == 'Magic_AdditionalCombat_Spear' )
			{
				effect = (CEntity)theGame.CreateEntity( trailsTemplate, thePlayer.GetWorldPosition() );
				//effect.CreateAttachment( GetMagicAddCombat().theta_weapon, 'weapon_tip' );
				effect.CreateAttachment( GetMagicAddCombat().theta_weapon, , Vector( 0, 0, 1.2 ) );
				effect.AddTag('sp_add_sword_trails');
				
				effect = (CEntity)theGame.CreateEntity( trailsTemplate, thePlayer.GetWorldPosition() );
				effect.CreateAttachment( GetMagicAddCombat().theta_weapon, , Vector( 0, 0, -100 ) );
				effect.AddTag('sp_add_sword_trails');
				effect.AddTag('sp_add_sword_trails2');
			}
			else
			if ( SPGetSpiritualBlade().active )
			{
				effect = (CEntity)theGame.CreateEntity( trailsTemplate, thePlayer.GetWorldPosition() );
				effect.CreateAttachment( thePlayer, 'r_weapon', Vector( 0, 0, 1.15 ), EulerAngles( 0, 0, 0 ) );
				effect.AddTag('sp_add_sword_trails');
			}
			else
			{
				effect = (CEntity)theGame.CreateEntity( trailsTemplate, thePlayer.GetWorldPosition() );
				effect.CreateAttachment( thePlayer, 'r_weapon', Vector( 0, 0, 0.9 ) );
				effect.AddTag('sp_add_sword_trails');
			}
		}
		
		effect_0 = theGame.GetEntityByTag( 'sp_add_sword_trails' );
		effect_1 = theGame.GetEntityByTag( 'sp_add_sword_trails2' );
		
		if ( GetMagicAddCombat().active && GetMagicAddCombat().GetCurrentStateName() == 'Magic_AdditionalCombat_Blades' )
		{
			if ( GetMagicAddCombat().animType == ATS_SweepBlades || GetMagicAddCombat().animType == ATS_ChargedAttackBlades || GetMagicAddCombat().animType == ATS_ComboBlades
				|| data.attackName == 'attack_heavy_special' || data.attackName == 'attack_light_special' )
			{
				effect_0.BreakAttachment();
				effect_0.CreateAttachment( GetMagicAddCombat().r_blade, , Vector( 0, 0, 2.1 ) );
				
				effect_1.BreakAttachment();
				effect_1.CreateAttachment( GetMagicAddCombat().l_bladeA, , Vector( 0, 0, 2.1 ) );
			}
			else
			{
				effect_0.BreakAttachment();
				effect_0.CreateAttachment( GetMagicAddCombat().r_blade, , Vector( 0, 0, 1.0 ) );
				
				effect_1.BreakAttachment();
				effect_1.CreateAttachment( GetMagicAddCombat().l_bladeA, , Vector( 0, 0, 1.0 ) );
			}
		}
		else
		if ( GetMagicAddCombat().active && GetMagicAddCombat().GetCurrentStateName() == 'Magic_AdditionalCombat_Spear' )
		{
			if ( data.attackName == 'attack_heavy_special' || data.attackName == 'attack_light_special' )
			{
				effect_0.BreakAttachment();
				effect_0.CreateAttachment( GetMagicAddCombat().theta_weapon, 'weapon_tip' );
				
				effect_1.BreakAttachment();
				effect_1.CreateAttachment( GetMagicAddCombat().theta_weapon, , Vector( 0, 0, -100 ) );
			}
			else
			if ( GetMagicAddCombat().animType == ATS_ShieldAttack )
			{
				effect_0.BreakAttachment();
				effect_0.CreateAttachment( GetMagicAddCombat().theta_weapon, 'weapon_tip' );
				
				effect_1.BreakAttachment();
				effect_1.CreateAttachment( GetMagicAddCombat().theta_weapon, , Vector( 0, 0, -100 ) );
			}
			else
			if ( GetMagicAddCombat().animType == ATS_Combo )
			{
				effect_0.BreakAttachment();
				effect_0.CreateAttachment( GetMagicAddCombat().theta_weapon, 'weapon_tip' );
			
				effect_1.BreakAttachment();
				effect_1.CreateAttachment( GetMagicAddCombat().theta_weapon, , Vector( 0, 0, -1.3 ) );
			}
			else
			{
				effect_0.BreakAttachment();
				effect_0.CreateAttachment( GetMagicAddCombat().theta_weapon, , Vector( 0, 0, 1.2 ) );
			
				effect_1.BreakAttachment();
				effect_1.CreateAttachment( GetMagicAddCombat().theta_weapon, , Vector( 0, 0, -100 ) );
			}
		}
		else
		if ( thePlayer.HasBuff( EET_AssassinBless ) )
		{
			if ( data.attackName == 'attack_heavy' || data.attackName == 'attack_heavy_special' )
			{
				effect_0.BreakAttachment();
				effect_0.CreateAttachment( thePlayer, 'r_weapon', Vector( 0, 0, 2.5 ) );
			}
			else if ( data.attackName == 'attack_light' || data.attackName == 'attack_light_special' )
			{
				effect_0.BreakAttachment();
				effect_0.CreateAttachment( thePlayer, 'r_weapon', Vector( 0, 0, 2.0 ) );
			}
		}
		else
		if ( ((W3PlayerWitcher)thePlayer).HasRunewordActive('Runeword 2 _Stats') )
		{
			if ( data.attackName == 'attack_heavy_special' )
			{
				effect_0.BreakAttachment();
				effect_0.CreateAttachment( thePlayer, 'r_weapon', Vector( 0, 0, 2.5 ) );
			}
			else
			if ( data.attackName == 'attack_light_special' )
			{
				effect_0.BreakAttachment();
				effect_0.CreateAttachment( thePlayer, 'r_weapon', Vector( 0, 0, 2.0 ) );
			}
		}
		else
		if ( SPGetSpiritualBlade().active )
		{
			if ( data.attackName == 'attack_heavy_special' )
			{
				effect_0.BreakAttachment();
				effect_0.CreateAttachment( thePlayer, 'r_weapon', Vector( 0, 0, 2.7 ), EulerAngles( 0, 0, 0 ) );
			}
			else
			if ( data.attackName == 'attack_light_special' )
			{
				effect_0.BreakAttachment();
				effect_0.CreateAttachment( thePlayer, 'r_weapon', Vector( 0, 0, 2.2 ) );
			}
			else
			{
				effect_0.BreakAttachment();
				effect_0.CreateAttachment( thePlayer, 'r_weapon', Vector( 0, 0, 1.15 ), EulerAngles( 0, 0, 0 ) );
			}
		}
		else
		{
			effect_0.BreakAttachment();
			effect_0.CreateAttachment( thePlayer, 'r_weapon', Vector( 0, 0, 0.9 ) );
		}
		
		
		if ( animEventType == AET_DurationStart && !GetMagicVigil().dodge_lock )
		{
			if ( SPGetUlacileBlade_1() ) 	{ tName = 'ulacile_blade_trail'; 	} 
			if ( SPGetFlameOfDawn_1() )		{ tName = 'flame_of_dawn_trail'; 	} 
			if ( SPGetWinterBlade_1() )		{ tName = 'flame_of_winter_trail'; 	}
			if ( SPGetPoisonBlade_1() )		{ tName = 'poison_blade_trail'; 		}
			if ( SPGetVampiricFlame_1() )	{ tName = 'vampiric_flame_trail'; 	}
			
			if ( GetMagicAddCombat().GetCurrentStateName() == 'Magic_AdditionalCombat_Blades' )
			{
				if ( GetMagicAddCombat().animType != ATS_LeftHandAttack )
				{
					effect_0.PlayEffect( tName );	
					effect_0.StopEffect( tName );
				}
				if ( GetMagicAddCombat().animType != ATS_HeavyRHandAttack && GetMagicAddCombat().animType != ATS_RightHandAttack )
				{
					effect_1.PlayEffect( tName );	
					effect_1.StopEffect( tName );	
				}
			}
			else
			if ( GetMagicAddCombat().GetCurrentStateName() == 'Magic_AdditionalCombat_Spear' )
			{
				effect_0.PlayEffect( tName );	
				effect_0.StopEffect( tName );
				effect_1.PlayEffect( tName );	
				effect_1.StopEffect( tName );	
			}
			else
			{
				effect_0.PlayEffect( tName );	
				effect_0.StopEffect( tName );
			}
		}
	}
	
	
	
	
	else if ( thePlayer.HasBuff( EET_LukatielSword ) && is_holding_sword_spells() && !GetMagicVigil().dodge_lock )
	{
		if ( thePlayer.GetStat( BCS_Focus ) >= 2.0f && !theGame.GetInGameConfigWrapper().GetVarValue('magic_spells_main', 'disable_effects_on_sword') 
			//&& GetMagicAddCombat().animType != ATS_SweepBlades && GetMagicAddCombat().animType != ATS_ChargedAttackBlades
			) 
		{
			if ( !theGame.GetEntityByTag( 'lukatiel_sword_trails' ) )
			{
				if ( GetMagicAddCombat().active && GetMagicAddCombat().GetCurrentStateName() == 'Magic_AdditionalCombat_Blades' )
				{
					effect = (CEntity)theGame.CreateEntity( getQSSpawner().SwordRingSpells.sword_ring_small_effects, thePlayer.GetWorldPosition() );
					effect.CreateAttachment( GetMagicAddCombat().r_blade, , Vector( 0, 0, 1.0 ) );
					effect.AddTag('lukatiel_sword_trails');
					
					effect = (CEntity)theGame.CreateEntity( getQSSpawner().SwordRingSpells.sword_ring_small_effects, thePlayer.GetWorldPosition() );
					effect.CreateAttachment( GetMagicAddCombat().l_bladeA, , Vector( 0, 0, 1.0 ) );
					effect.AddTag('lukatiel_sword_trails');
					effect.AddTag('lukatiel_sword_trails2');
				}
				else
				if ( GetMagicAddCombat().active && GetMagicAddCombat().GetCurrentStateName() == 'Magic_AdditionalCombat_Spear' )
				{
					effect = (CEntity)theGame.CreateEntity( getQSSpawner().SwordRingSpells.sword_ring_small_effects, thePlayer.GetWorldPosition() );
					//effect.CreateAttachment( GetMagicAddCombat().theta_weapon, 'weapon_tip' );
					effect.CreateAttachment( GetMagicAddCombat().theta_weapon, , Vector( 0, 0, 1.5 ) );
					effect.AddTag('lukatiel_sword_trails');
					
					effect = (CEntity)theGame.CreateEntity( getQSSpawner().SwordRingSpells.sword_ring_small_effects, thePlayer.GetWorldPosition() );
					effect.CreateAttachment( GetMagicAddCombat().theta_weapon, , Vector( 0, 0, -100 ) );
					effect.AddTag('lukatiel_sword_trails');
					effect.AddTag('lukatiel_sword_trails2');
				}
				else
				{
					effect = (CEntity)theGame.CreateEntity( getQSSpawner().SwordRingSpells.sword_ring_small_effects, thePlayer.GetWorldPosition() );
					//effect.CreateAttachment( thePlayer, 'r_weapon', Vector( 0, 0, 1.0 ) );
					effect.CreateAttachment( theGame.GetEntityByTag( 'sword_ring_standard_effects_default' ), , Vector( 0, 0, 0.5 ) );
					
					effect.AddTag('lukatiel_sword_trails');
				}
			}
			
			if ( GetMagicAddCombat().active && GetMagicAddCombat().GetCurrentStateName() == 'Magic_AdditionalCombat_Blades' )
			{
				effect_0 = theGame.GetEntityByTag( 'lukatiel_sword_trails' );
				effect_1 = theGame.GetEntityByTag( 'lukatiel_sword_trails2' );
				if ( GetMagicAddCombat().animType == ATS_SweepBlades || GetMagicAddCombat().animType == ATS_ChargedAttackBlades || GetMagicAddCombat().animType == ATS_ComboBlades
					|| data.attackName == 'attack_heavy_special' || data.attackName == 'attack_light_special' )
				{
					effect_0.BreakAttachment();
					effect_0.CreateAttachment( GetMagicAddCombat().r_blade, , Vector( 0, 0, 2.1 ) );
					
					effect_1.BreakAttachment();
					effect_1.CreateAttachment( GetMagicAddCombat().l_bladeA, , Vector( 0, 0, 2.1 ) );
				}
				else
				{
					effect_0.BreakAttachment();
					effect_0.CreateAttachment( GetMagicAddCombat().r_blade, , Vector( 0, 0, 1.0 ) );
					
					effect_1.BreakAttachment();
					effect_1.CreateAttachment( GetMagicAddCombat().l_bladeA, , Vector( 0, 0, 1.0 ) );
				}
			}
			
			if ( GetMagicAddCombat().active && GetMagicAddCombat().GetCurrentStateName() == 'Magic_AdditionalCombat_Spear' )
			{
				effect_0 = theGame.GetEntityByTag( 'lukatiel_sword_trails' );
				effect_1 = theGame.GetEntityByTag( 'lukatiel_sword_trails2' );
				
				if ( data.attackName == 'attack_heavy_special' || data.attackName == 'attack_light_special' )
				{
					effect_0.BreakAttachment();
					effect_0.CreateAttachment( GetMagicAddCombat().theta_weapon, 'weapon_tip' );
					
					effect_1.BreakAttachment();
					effect_1.CreateAttachment( GetMagicAddCombat().theta_weapon, , Vector( 0, 0, -100 ) );
				}
				else
				if ( GetMagicAddCombat().animType == ATS_ShieldAttack )
				{
					effect_0.BreakAttachment();
					effect_0.CreateAttachment( GetMagicAddCombat().theta_weapon, 'weapon_tip' );
					
					effect_1.BreakAttachment();
					effect_1.CreateAttachment( GetMagicAddCombat().theta_weapon, , Vector( 0, 0, -100 ) );
				}
				else
				if ( GetMagicAddCombat().animType == ATS_Combo )
				{
					effect_0.BreakAttachment();
					effect_0.CreateAttachment( GetMagicAddCombat().theta_weapon, 'weapon_tip' );
				
					effect_1.BreakAttachment();
					effect_1.CreateAttachment( GetMagicAddCombat().theta_weapon, , Vector( 0, 0, -1.3 ) );
				}
				
				else
				{
					effect_0.BreakAttachment();
					effect_0.CreateAttachment( GetMagicAddCombat().theta_weapon, , Vector( 0, 0, 1.5 ) );
				
					effect_1.BreakAttachment();
					effect_1.CreateAttachment( GetMagicAddCombat().theta_weapon, , Vector( 0, 0, -100 ) );
				}
			}
			
			effect_0 = theGame.GetEntityByTag( 'lukatiel_sword_trails' );
			effect_1 = theGame.GetEntityByTag( 'lukatiel_sword_trails2' );
			switch( GetWitcherPlayer().GetEquippedSign() )
			{
				case ST_Aard:
					{
						if ( GetMagicAddCombat().GetCurrentStateName() == 'Magic_AdditionalCombat_Blades' )
						{
							if ( GetMagicAddCombat().animType != ATS_LeftHandAttack )
							{
								effect_0.PlayEffectSingle('sword_aard_trail');	
								effect_0.StopEffect('sword_aard_trail');
							}
							if ( GetMagicAddCombat().animType != ATS_HeavyRHandAttack && GetMagicAddCombat().animType != ATS_RightHandAttack )
							{
								effect_1.PlayEffectSingle('sword_aard_trail');	
								effect_1.StopEffect('sword_aard_trail');	
							}
						}
						else
						if ( GetMagicAddCombat().GetCurrentStateName() == 'Magic_AdditionalCombat_Spear' )
						{
							effect_0.PlayEffectSingle('sword_aard_trail');	
							effect_0.StopEffect('sword_aard_trail');
							effect_1.PlayEffectSingle('sword_aard_trail');	
							effect_1.StopEffect('sword_aard_trail');	
						}
						else
						{
							effect_0.PlayEffectSingle('sword_aard_trail');	
							effect_0.StopEffect('sword_aard_trail');	
						}
					}
					break;
				case ST_Axii:
					{
						if ( GetMagicAddCombat().GetCurrentStateName() == 'Magic_AdditionalCombat_Blades' )
						{
							if ( GetMagicAddCombat().animType != ATS_LeftHandAttack )
							{
								effect_0.PlayEffectSingle('sword_axii_trail');	
								effect_0.StopEffect('sword_axii_trail');	
							}
							if ( GetMagicAddCombat().animType != ATS_HeavyRHandAttack && GetMagicAddCombat().animType != ATS_RightHandAttack )
							{
								effect_1.PlayEffectSingle('sword_axii_trail');	
								effect_1.StopEffect('sword_axii_trail');	
							}
						}
						else
						if ( GetMagicAddCombat().GetCurrentStateName() == 'Magic_AdditionalCombat_Spear' )
						{
							effect_0.PlayEffectSingle('sword_axii_trail');	
							effect_0.StopEffect('sword_axii_trail');
							effect_1.PlayEffectSingle('sword_axii_trail');	
							effect_1.StopEffect('sword_axii_trail');	
						}
						else
						{
							effect_0.PlayEffectSingle('sword_axii_trail');	
							effect_0.StopEffect('sword_axii_trail');	
						}
					}
					break;
				case ST_Igni:
					{
						if ( GetMagicAddCombat().GetCurrentStateName() == 'Magic_AdditionalCombat_Blades' )
						{
							if ( GetMagicAddCombat().animType != ATS_LeftHandAttack )
							{
								effect_0.PlayEffectSingle('sword_igni_trail');	
								effect_0.StopEffect('sword_igni_trail');
							}
							if ( GetMagicAddCombat().animType != ATS_HeavyRHandAttack && GetMagicAddCombat().animType != ATS_RightHandAttack )
							{
								effect_1.PlayEffectSingle('sword_igni_trail');	
								effect_1.StopEffect('sword_igni_trail');	
							}
						}
						else
						if ( GetMagicAddCombat().GetCurrentStateName() == 'Magic_AdditionalCombat_Spear' )
						{
							effect_0.PlayEffectSingle('sword_igni_trail');	
							effect_0.StopEffect('sword_igni_trail');
							effect_1.PlayEffectSingle('sword_igni_trail');	
							effect_1.StopEffect('sword_igni_trail');	
						}
						else
						{
							effect_0.PlayEffectSingle('sword_igni_trail');	
							effect_0.StopEffect('sword_igni_trail');
						}
					}
					break;
				case ST_Yrden:
					{
						if ( GetMagicAddCombat().GetCurrentStateName() == 'Magic_AdditionalCombat_Blades' )
						{
							if ( GetMagicAddCombat().animType != ATS_LeftHandAttack )
							{
								effect_0.PlayEffectSingle('sword_yrden_trail');	
								effect_0.StopEffect('sword_yrden_trail');
							}
							if ( GetMagicAddCombat().animType != ATS_HeavyRHandAttack && GetMagicAddCombat().animType != ATS_RightHandAttack )
							{
								effect_1.PlayEffectSingle('sword_yrden_trail');	
								effect_1.StopEffect('sword_yrden_trail');	
							}
						}
						else
						if ( GetMagicAddCombat().GetCurrentStateName() == 'Magic_AdditionalCombat_Spear' )
						{
							effect_0.PlayEffectSingle('sword_yrden_trail');	
							effect_0.StopEffect('sword_yrden_trail');
							effect_1.PlayEffectSingle('sword_yrden_trail');	
							effect_1.StopEffect('sword_yrden_trail');	
						}
						else
						{
							effect_0.PlayEffectSingle('sword_yrden_trail');	
							effect_0.StopEffect('sword_yrden_trail');	
						}
					}
					break;
				case ST_Quen:
					{
						if ( GetMagicAddCombat().GetCurrentStateName() == 'Magic_AdditionalCombat_Blades' )
						{
							if ( GetMagicAddCombat().animType != ATS_LeftHandAttack )
							{
								effect_0.PlayEffectSingle('sword_quen_trail');	
								effect_0.StopEffect('sword_quen_trail');
							}
							if ( GetMagicAddCombat().animType != ATS_HeavyRHandAttack && GetMagicAddCombat().animType != ATS_RightHandAttack )
							{
								effect_1.PlayEffectSingle('sword_quen_trail');	
								effect_1.StopEffect('sword_quen_trail');	
							}
						}
						else
						if ( GetMagicAddCombat().GetCurrentStateName() == 'Magic_AdditionalCombat_Spear' )
						{
							effect_0.PlayEffectSingle('sword_quen_trail');	
							effect_0.StopEffect('sword_quen_trail');
							effect_1.PlayEffectSingle('sword_quen_trail');	
							effect_1.StopEffect('sword_quen_trail');	
						}
						else
						{
							effect_0.PlayEffectSingle('sword_quen_trail');	
							effect_0.StopEffect('sword_quen_trail');
						}
					}
					break;
				default:		
					break;
			}
		}
	}
	else
	{
		if ( theGame.GetEntityByTag( 'lukatiel_sword_trails' ) )
		{
			effect_0 = theGame.GetEntityByTag( 'lukatiel_sword_trails' );
			effect_0.RemoveTag('lukatiel_sword_trails');
			effect_0.StopAllEffects();
			effect_0.DestroyAfter(3);
		}
		if ( theGame.GetEntityByTag( 'lukatiel_sword_trails2' ) )
		{
			effect_0 = theGame.GetEntityByTag( 'lukatiel_sword_trails2' );
			effect_0.RemoveTag('lukatiel_sword_trails2');
			effect_0.StopAllEffects();
			effect_0.DestroyAfter(3);
		}
	}
	
	if ( !SPGetFlameOfDawn_1() && !SPGetUlacileBlade_1() && !SPGetWinterBlade_1() && !SPGetPoisonBlade_1() && !SPGetVampiricFlame_1() )
	{
		if ( theGame.GetEntityByTag( 'sp_add_sword_trails' ) )
		{
			effect_0 = theGame.GetEntityByTag( 'sp_add_sword_trails' );
			effect_0.RemoveTag('sp_add_sword_trails');
			effect_0.StopAllEffects();
			effect_0.DestroyAfter(3);
		}
		if ( theGame.GetEntityByTag( 'sp_add_sword_trails2' ) )
		{
			effect_0 = theGame.GetEntityByTag( 'sp_add_sword_trails2' );
			effect_0.RemoveTag('sp_add_sword_trails2');
			effect_0.StopAllEffects();
			effect_0.DestroyAfter(3);
		}
	}
	
	
	
	if ( data.attackName == 'attack_heavy_special' )
	{
		if ( animEventType == AET_DurationEnd )
		{
			if( GetMagicVigil().can_cast_rend_lukatiel ) 
			{
				GetMagicVigil().GotoState('SwordRingSpells');
			}
			
			if( SPGetVampiricFlame_1() ) 
			{
				SPGetVampiricFlame_1().vampiricRend();
			}
			
			if( SPGetUlacileBlade_1() ) 
			{
				SPGetUlacileBlade_1().ulacileRend();
			}
			
			if( SPGetIceBlade_1() ) 
			{
				SPGetIceBlade_1().iceSwordRend();
			}
			
			if( SPGetFlameOfDawn_1() ) 
			{
				SPGetFlameOfDawn_1().meteorFireRend();
			}
			
			if( SPGetWinterBlade_1() ) 
			{
				SPGetWinterBlade_1().meteorWinterRend();
			}
		}
	}
	
	if ( GetMagicVigil().spell_name == 'death_from_behind' )
	{
		range_name = 'runeword2_heavy';		
		//weaponEntity = thePlayer.inv.GetItemEntityUnsafe(thePlayer.inv.GetItemFromSlot(data.weaponSlot));
		//weaponEntity.PlayEffectSingle('heavy_trail_extended_fx');
	}
	
	//theGame.witcherLog.AddMessage("RANGE NAME  " + (string)range_name );
	
	if (GetMagicVigil().spell_name == 'death_harbinger' || GetMagicVigil().spell_name == 'ardent' || GetMagicVigil().spell_name == 'zeitgeist' )
	{
		range_name = 'empty_rangeee';		
		//weaponEntity = thePlayer.inv.GetItemEntityUnsafe(thePlayer.inv.GetItemFromSlot(data.weaponSlot));
		//weaponEntity.PlayEffectSingle('heavy_trail_extended_fx');
	}
	
	
	//returnData.attackName = 'attack_heavy_knockdown';
	
	if ( GetMagicAddCombat().active && !thePlayer.IsPerformingFinisher() && GetMagicAddCombat().GetCurrentStateName() == 'Magic_AdditionalCombat_Blades'  )
	{
		
		//GetMagicAddCombat().r_blade.PlayEffect('appear_blink_hit');
		//GetMagicAddCombat().l_blade.PlayEffect('appear_blink_hit');
		//	data.attackName == 'attack_heavy_special' || data.attackName != 'attack_light_special' 
		if ( data.attackName == 'attack_light_special' )
		{
		}
		else
		if ( data.attackName == 'attack_heavy_special' )
		{
		}
		if ( GetMagicAddCombat().animType == ATS_ComboBlades )
		{
			//returnData.attackName			= 'attack_light_special';
			returnData.attackName			= 'attack_light';
			returnData.hitReactionType 		= 1; 
			returnData.swingDir 			= 2; 
			returnData.soundAttackType 		= 'wpn_slice';	
			
			returnData.Can_Parry_Attack 	= false; 		
			returnData.canBeDodged 			= true;
		}
		else
		if ( GetMagicAddCombat().animType == ATS_SweepBlades )
		{
			returnData.attackName			= 'attack_light_knockdown';
			returnData.hitReactionType 		= 2; 
			
			returnData.Can_Parry_Attack 	= false; 		
			returnData.canBeDodged 			= false;
			
			returnData.soundAttackType 		= 'wpn_slice';	
		}
		else
		if ( GetMagicAddCombat().animType == ATS_ChargedAttackBlades )
		{
			returnData.attackName			= 'attack_light';
			returnData.hitReactionType 		= 1; 
			
			returnData.Can_Parry_Attack 	= false; 		
			returnData.canBeDodged 			= true;
			
			returnData.soundAttackType 		= 'wpn_slice';	
		}
		else
		if ( GetMagicAddCombat().animType == ATS_HeavyRHandAttack )
		{
			returnData.attackName			= 'attack_heavy';
			returnData.hitReactionType 		= 2; 
			
			returnData.Can_Parry_Attack 	= true; 		
			returnData.canBeDodged 			= true;
			
			returnData.soundAttackType 		= 'wpn_slice';	
		}
		else
		if ( GetMagicAddCombat().animType == ATS_ShortCombo )
		{
			returnData.attackName			= 'attack_light';
			returnData.hitReactionType 		= 1; 
			
			returnData.Can_Parry_Attack 	= true; 		
			returnData.canBeDodged 			= true;
			
			returnData.soundAttackType 		= 'wpn_slice';	
		}
		else
		{
			returnData.attackName			= 'attack_light';
			returnData.hitReactionType 		= 1; 
			
			returnData.Can_Parry_Attack 	= true; 		
			returnData.canBeDodged 			= true;
			
			returnData.soundAttackType 		= 'wpn_slice';	
		}
		
		if ( animEventType == AET_DurationStart )
		{
			//theGame.witcherLog.AddMessage("<font size=\"40\">" + GetAnimNameFromEventAnimInfo(animInfo) + "</font>"  );
			//theGame.witcherLog.AddMessage("<font size=\"40\">" + GetLocalAnimTimeFromEventAnimInfo(animInfo) 
			//+ " | " + GetEventDurationFromEventAnimInfo(animInfo) + "</font>"  );
			rightBladeEff 	= false;
			leftBladeEff 	= false;
			bothBladesEff	= false;
			customHand		= false;
		
			if ( data.attackName == 'attack_light_special' )
			{
				if ( !theGame.GetEntityByTag( 'lukatiel_sword_trails' ) && !theGame.GetEntityByTag( 'sp_add_sword_trails' ) )
				{
					GetMagicAddCombat().r_blade.PlayEffect('light_trail_fx_blade_combo');
					GetMagicAddCombat().l_blade.PlayEffect('light_trail_fx_blade_combo');
				}
			}
			else
			if ( data.attackName == 'attack_heavy_special' )
			{
			}
			else
			if ( GetMagicAddCombat().animType == ATS_ComboBlades )
			{
				if ( !theGame.GetEntityByTag( 'lukatiel_sword_trails' ) && !theGame.GetEntityByTag( 'sp_add_sword_trails' ) )
				{
					GetMagicAddCombat().r_blade.PlayEffect('light_trail_fx_blade_combo');
					GetMagicAddCombat().l_blade.PlayEffect('light_trail_fx_blade_combo');
				}
				GetMagicAddCombat().r_blade.SoundEvent("cmb_wildhunt_boss_weapon_swoosh");
			}
			else
			if ( GetMagicAddCombat().animType == ATS_SweepBlades )
			{
				if ( !theGame.GetEntityByTag( 'lukatiel_sword_trails' ) && !theGame.GetEntityByTag( 'sp_add_sword_trails' ) )
				{
					GetMagicAddCombat().r_blade.PlayEffect('sweep_attack_trail');
					GetMagicAddCombat().l_blade.PlayEffect('sweep_attack_trail');
				}
				GetMagicAddCombat().r_blade.SoundEvent("cmb_wildhunt_boss_weapon_swoosh");
				GetMagicAddCombat().l_blade.SoundEvent("cmb_wildhunt_boss_weapon_swoosh");
			}
			else
			if ( GetMagicAddCombat().animType == ATS_ChargedAttackBlades )
			{ 
				if ( !theGame.GetEntityByTag( 'lukatiel_sword_trails' ) && !theGame.GetEntityByTag( 'sp_add_sword_trails' ) )
				{
					GetMagicAddCombat().r_blade.PlayEffect('light_trail_fx_blade_combo');
					GetMagicAddCombat().l_blade.PlayEffect('light_trail_fx_blade_combo');
				}
				GetMagicAddCombat().r_blade.SoundEvent("cmb_wildhunt_boss_weapon_swoosh");
				GetMagicAddCombat().l_blade.SoundEvent("cmb_wildhunt_boss_weapon_swoosh");
			}
			else
			{
				if ( StrContains( StrLower( NameToString( animEventName ) ), "rhand" ) )
				{
					rightBladeEff = true;
					customHand 		= true;
				}
				else
				if ( StrContains( StrLower( NameToString( animEventName ) ), "lhand" ) )
				{
					leftBladeEff = true;
					customHand 		= true;
				}
				else
				if ( StrContains( StrLower( NameToString( animEventName ) ), "2hands" ) )
				{
					bothBladesEff 	= true;
					customHand 		= true;
				}
				
				if ( GetMagicAddCombat().animType == ATS_RightHandAttack )
				{
					GetMagicAddCombat().r_blade.PlayEffect('light_trail_fx_blade');
					GetMagicAddCombat().r_bladeA.PlayEffect('light_trail_fx_blade');
					GetMagicAddCombat().r_blade.SoundEvent("cmb_weapon_swoosh_light_slow");
				}
				else
				if ( GetMagicAddCombat().animType == ATS_LeftHandAttack )
				{
					GetMagicAddCombat().l_blade.PlayEffect('light_trail_fx_blade');
					GetMagicAddCombat().l_bladeA.PlayEffect('light_trail_fx_blade');
					GetMagicAddCombat().l_blade.SoundEvent("cmb_weapon_swoosh_light_slow");
				}
				else
				if ( GetMagicAddCombat().animType == ATS_HeavyRHandAttack )
				{
					if ( customHand )
					{
						if ( rightBladeEff )
						{
							GetMagicAddCombat().r_blade.PlayEffect('heavy_trail_fx_blade');
							GetMagicAddCombat().r_bladeA.PlayEffect('heavy_trail_fx_blade');
							
							GetMagicAddCombat().r_blade.SoundEvent("cmb_weapon_swoosh_heavy_slow");
						}
						else if ( leftBladeEff )
						{
							GetMagicAddCombat().l_blade.PlayEffect('heavy_trail_fx_blade');
							GetMagicAddCombat().l_bladeA.PlayEffect('heavy_trail_fx_blade');
							
							GetMagicAddCombat().l_blade.SoundEvent("cmb_weapon_swoosh_heavy_slow");
						}
						else
						{
							GetMagicAddCombat().r_blade.PlayEffect('heavy_trail_fx_blade');
							GetMagicAddCombat().r_bladeA.PlayEffect('heavy_trail_fx_blade');
							GetMagicAddCombat().l_blade.PlayEffect('heavy_trail_fx_blade');
							GetMagicAddCombat().l_bladeA.PlayEffect('heavy_trail_fx_blade');
							
							GetMagicAddCombat().r_blade.SoundEvent("cmb_weapon_swoosh_heavy_slow");
							GetMagicAddCombat().l_blade.SoundEvent("cmb_weapon_swoosh_heavy_slow");
						}
					}
					else
					{
						GetMagicAddCombat().r_blade.PlayEffect('heavy_trail_fx_blade');
						GetMagicAddCombat().r_bladeA.PlayEffect('heavy_trail_fx_blade');
						
						GetMagicAddCombat().r_blade.SoundEvent("cmb_weapon_swoosh_heavy_slow");
					}
				}
				else
				if ( GetMagicAddCombat().animType == ATS_ShortCombo )
				{
					if ( customHand )
					{
						if ( rightBladeEff )
						{
							GetMagicAddCombat().r_blade.PlayEffect('light_trail_fx_blade');
							GetMagicAddCombat().r_bladeA.PlayEffect('light_trail_fx_blade');
							
							GetMagicAddCombat().r_blade.SoundEvent("cmb_weapon_swoosh_light_slow");
						}
						else if ( leftBladeEff )
						{
							GetMagicAddCombat().l_blade.PlayEffect('light_trail_fx_blade');
							GetMagicAddCombat().l_bladeA.PlayEffect('light_trail_fx_blade');
							
							GetMagicAddCombat().l_blade.SoundEvent("cmb_weapon_swoosh_light_slow");
						}
						else
						{
							GetMagicAddCombat().r_blade.PlayEffect('light_trail_fx_blade');
							GetMagicAddCombat().r_bladeA.PlayEffect('light_trail_fx_blade');
							GetMagicAddCombat().l_blade.PlayEffect('light_trail_fx_blade');
							GetMagicAddCombat().l_bladeA.PlayEffect('light_trail_fx_blade');
							
							GetMagicAddCombat().r_blade.SoundEvent("cmb_weapon_swoosh_light_slow");
							GetMagicAddCombat().l_blade.SoundEvent("cmb_weapon_swoosh_light_slow");
						}
					}
					else
					{
						GetMagicAddCombat().r_blade.PlayEffect('light_trail_fx_blade');
						GetMagicAddCombat().r_bladeA.PlayEffect('light_trail_fx_blade');
						GetMagicAddCombat().l_blade.PlayEffect('light_trail_fx_blade');
						GetMagicAddCombat().l_bladeA.PlayEffect('light_trail_fx_blade');
						
						GetMagicAddCombat().r_blade.SoundEvent("cmb_weapon_swoosh_light_slow");
						GetMagicAddCombat().l_blade.SoundEvent("cmb_weapon_swoosh_light_slow");
					}
				}
			}
		}
		
		if ( animEventType == AET_DurationEnd )
		{
			if ( GetMagicAddCombat().animType == ATS_ComboBlades )
			{
				if ( !thePlayer.HasStaminaToUseAction(ESAT_LightAttack) )
				{
					GetMagicAddCombat().SetBladesInterruptedBySp();
					thePlayer.SoundEvent("gui_no_stamina");
					GetMagicAddCombat().OnAttackInterrupt( true );
				}
			}
		
			if ( GetMagicAddCombat().animType == ATS_ShortCombo )
			{
				if ( !thePlayer.HasStaminaToUseAction(ESAT_LightAttack) )
				{
					GetMagicAddCombat().SetBladesInterruptedBySp();
					thePlayer.SoundEvent("gui_no_stamina");
					GetMagicAddCombat().OnAttackInterrupt( true );
				}
				else
				{
					GetMagicAddCombat().getActorTarget();
				}
			}
		
			GetMagicAddCombat().SetBladeAttackEnd_Spells();
		
			if ( GetMagicAddCombat().animType == ATS_ComboBlades )
			{
				GetMagicAddCombat().getActorTarget();
			}
		
			if( theGame.GetInGameConfigWrapper().GetVarValue( 'Gameplay', 'AutomaticFinishersEnabled' ) == "true" )
			{
				GetMagicVigil().AddTimer('check_for_finisher_hack', 0.f, true );
				GetMagicVigil().AddTimer('check_for_finisher_hack_cancel', 1 );
			}
		}
	}
	else
	if ( GetMagicAddCombat().active /*&& GetMagicAddCombat().animType != ATS_None*/ 
		&& !thePlayer.IsPerformingFinisher() && GetMagicAddCombat().GetCurrentStateName() == 'Magic_AdditionalCombat_Spear'  )
	{
		if ( GetMagicAddCombat().animType == ATS_HeavySlash )
		{
			returnData.attackName			= 'attack_heavy';
			returnData.hitReactionType 		= 2; 
			
			returnData.Can_Parry_Attack 	= true; 		
			returnData.canBeDodged 			= true;
		}
		else
		if ( GetMagicAddCombat().animType == ATS_Thrust || GetMagicAddCombat().animType == ATS_Far )
		{
			returnData.attackName			= 'attack_heavy';
			returnData.hitReactionType 		= 2; 
			
			returnData.Can_Parry_Attack 	= false; 		
			returnData.canBeDodged 			= false;
		}
		else
		if ( GetMagicAddCombat().animType == ATS_ShieldAttack )
		{
			returnData.attackName			= 'attack_light_knockdown';
			returnData.hitReactionType 		= 2; 
			
			returnData.Can_Parry_Attack 	= false; 		
			returnData.canBeDodged 			= false;
		}
		else
		if ( GetMagicAddCombat().animType == ATS_Combo )
		{
			//returnData.attackName			= 'attack_light_special';
			returnData.attackName			= 'attack_light';
			returnData.hitReactionType 		= 1; 
			
			returnData.Can_Parry_Attack 	= false; 		
			returnData.canBeDodged 			= true;
		}
		
		returnData.soundAttackType 		= 'wpn_slice';		
		
		if ( animEventType == AET_DurationEnd )
		{
			if ( returnData.attackName == 'attack_light_special' || returnData.attackName == 'attack_heavy_special' )
			{
				GetMagicAddCombat().RemoveTimer('playBlinkHit' );
			}
		
			if ( GetMagicAddCombat().animType == ATS_Combo )
			{
				if ( !thePlayer.HasStaminaToUseAction(ESAT_LightAttack) )
				{
					thePlayer.SoundEvent("gui_no_stamina");
					thePlayer.GetRootAnimatedComponent().PlaySlotAnimationAsync( '', 'PLAYER_SLOT' );
					GetMagicAddCombat().OnAttackInterrupt();
				}
				else
				{
					GetMagicAddCombat().getActorTarget();
				}
			}
		
			if ( GetMagicAddCombat().animType != ATS_None )
			{
				GetMagicAddCombat().OnActualAttackEnd();
			}
			
			//GetMagicAddCombat().theta_weapon.DestroyEffect('blink_hit');
			//GetMagicAddCombat().theta_weapon.StopEffect('theta_blade_trail');
			
			if( theGame.GetInGameConfigWrapper().GetVarValue( 'Gameplay', 'AutomaticFinishersEnabled' ) == "true" )
			{
				GetMagicVigil().AddTimer('check_for_finisher_hack', 0.f, true );
				GetMagicVigil().AddTimer('check_for_finisher_hack_cancel', 1 );
			}
		}
		
		if ( animEventType == AET_DurationStart )
		{
			//theGame.witcherLog.AddMessage("<font size=\"40\">" + animEventName + "</font>"  );
		
			if ( !GetSummonedShield().performingCounter )
			{
				//GetMagicAddCombat().theta_weapon.PlayEffect('blink_hit');
				//GetMagicAddCombat().theta_weapon.PlayEffect('appear_blink_hit');
				//GetMagicAddCombat().AddTimer('playBlinkHit', 0.05, true );
				if ( returnData.attackName == 'attack_light_special' || returnData.attackName == 'attack_heavy_special' )
				{
					GetMagicAddCombat().theta_weapon.PlayEffect('appear_blink_hit');
					GetMagicAddCombat().AddTimer('playBlinkHit', 0.025, true );
					GetMagicAddCombat().theta_weapon.PlayEffect('theta_blade_trail');
				}
				else
				if ( GetMagicAddCombat().animType == ATS_HeavySlash )
				{
					GetMagicAddCombat().theta_weapon.PlayEffect('theta_blade_trail');
				}
				else
				if( GetMagicAddCombat().animType == ATS_Thrust || GetMagicAddCombat().animType == ATS_Far )
				{
					GetMagicAddCombat().theta_weapon.PlayEffect('appear_blink_hit');
					GetMagicAddCombat().AddTimer('playBlinkHit', 0.025, true );
				}
				else
				if( GetMagicAddCombat().animType == ATS_Charge )
				{
					GetMagicAddCombat().theta_weapon.PlayEffect('appear_blink_hit');
					GetMagicAddCombat().AddTimer('playBlinkHit', 0.025, true );
					GetMagicAddCombat().theta_weapon.PlayEffect('theta_blade_trail');
				}
				else
				if( GetMagicAddCombat().animType == ATS_Combo )
				{
					GetMagicAddCombat().theta_weapon.SoundEvent("cmb_wildhunt_boss_weapon_swoosh");
					GetMagicAddCombat().theta_weapon.PlayEffect('theta_blade_trail_wide');
					/*
					if ( 
						animEventName == 'Attack_3' || animEventName == 'Attack_4' ||
						animEventName == 'Attack_4_03' || animEventName == 'Attack_5_03' || animEventName == 'Attack_6_03' ||
						animEventName == 'Attack_7_03' || animEventName == 'Attack_8_03' 
						)
					{
						GetMagicAddCombat().setCustomAngle(360);
					}
					else
					{
						GetMagicAddCombat().setCustomAngle(180);
					}
					*/
					//man_mage_melee_attack_03_addCSpells
					//	3,4 	  - 360
					//	4,5,6,7,8 - 360 
					GetMagicAddCombat().setCustomAngle(360);
				}
			}
			
			if ( GetMagicAddCombat().animType == ATS_ShieldAttack )
			{
				GetMagicAddCombat().theta_weapon.SoundEvent("cmb_wildhunt_boss_weapon_swoosh");
				GetMagicAddCombat().theta_weapon.PlayEffect('shield_attack_trail');	 
			}
		}
		
		if ( thePlayer.IsPerformingFinisher() )
		{
			//theGame.witcherLog.AddMessage("<font size=\"40\">" + "IsPerformingFinisher" + "</font>"  );
		}
	}

	if ( GetSummonedShield().performingCounter && !thePlayer.IsPerformingFinisher() )
	{
		if ( GetSummonedShield().shieldAttack )
		{
			returnData.rangeName 			= 'nope';				   
			returnData.Can_Parry_Attack 	= false; 		
			returnData.canBeDodged 			= false;
		}
	
		if ( animEventType == AET_DurationStart )
		{
			if ( GetSummonedShield().shieldAttack )
			{
				GetMagicAddCombat().theta_weapon.PlayEffect('theta_blade_trail');
				GetMagicAddCombat().theta_weapon.PlayEffect('appear_blink_hit');
				GetMagicAddCombat().AddTimer('playBlinkHit', 0.025, true );
			}
		}
		
		if ( animEventType == AET_DurationEnd )
		{
			GetSummonedShield().OnCounterEnd();
			
			thePlayer.SetBIsCombatActionAllowed( true );
			thePlayer.SetBIsInputAllowed( true, 'OnCombatActionEnd' );
			
			//GetMagicAddCombat().theta_weapon.StopEffect('theta_blade_trail');
			GetMagicAddCombat().RemoveTimer('playBlinkHit' );
		}
	}
	
	
	
	if ( GetMagicDreamer().active && GetMagicDreamer().magicalSword.currentlyActive && StrContains( NameToString( GetAnimNameFromEventAnimInfo(animInfo) ), "man_geralt_sword_attack" ) )
	{
		if ( animEventType == AET_DurationStart )
		{
			GetMagicDreamer().OnSwordlessMeleeStart();
			//GetMagicDreamer().magicalSword.OnSwordlessMeleeEnd();
			
			//theGame.witcherLog.AddMessage("AET_DurationStart"  );
			
			//GetMagicDreamer().magicalSword.SoundEvent("cmb_wildhunt_boss_weapon_swoosh");
			switch( GetWitcherPlayer().GetEquippedSign() )
			{
				case ST_Yrden:
					{
						GetMagicDreamer().magicalSword.SoundEvent("monster_golem_cmb_swoosh_light");
						GetMagicDreamer().magicalSword.PlayEffect('yrden_trail');
					}
					break;
				case ST_Quen:
					{
						GetMagicDreamer().magicalSword.SoundEvent("monster_golem_ifryt_cmb_swoosh_light");
						GetMagicDreamer().magicalSword.PlayEffect('quen_trail');
					}
					break;
				
				case ST_Igni:
					{
						GetMagicDreamer().magicalSword.SoundEvent("fx_fire_geralt_fire_hit");
						GetMagicDreamer().magicalSword.PlayEffect('igni_trail');
					}
					break;
				case ST_Axii:
					{
						GetMagicDreamer().magicalSword.SoundEvent("cmb_wildhunt_boss_weapon_swoosh");
						GetMagicDreamer().magicalSword.PlayEffect('axii_trail');
					}
					break;
				case ST_Aard:
					{
						GetMagicDreamer().magicalSword.SoundEvent("monster_golem_cmb_swoosh_heavy");
						GetMagicDreamer().magicalSword.PlayEffect('aard_trail');
					}
					break;
				default:		
					break;
			}
			
		}
	
		if ( animEventType == AET_DurationEnd )
		{
			GetMagicDreamer().OnSwordlessMeleeEnd();
			//GetMagicDreamer().magicalSword.OnSwordlessMeleeEnd();
			
			//theGame.witcherLog.AddMessage( GetMagicDreamer().GetCurrentStateName() + " | " + GetMagicDreamer().swordless_spell_name );
			//theGame.witcherLog.AddMessage( GetAnimNameFromEventAnimInfo(animInfo) );
		}
		
		range_name = 'empty_rangeee';
	}
	
	if ( SPGetSpiritualBlade() )
	{
		if ( animEventType == AET_DurationStart )
		{
			if ( SPGetSpiritualBlade().sakura )
			{
				returnData.attackName				= 'nope';
				range_name = 'empty_rangeee';
				
				SPGetSpiritualBlade().SoundEvent("cmb_wildhunt_boss_weapon_swoosh");
				SPGetSpiritualBlade().SoundEvent("cmb_wildhunt_boss_weapon_swoosh");
				SPGetSpiritualBlade().PlayEffect('appear_blink_hit_final');
			}
			else
			if ( ( SPGetSpiritualBlade().doingSpecialMeleeHorizontal || SPGetSpiritualBlade().doingSpecialMeleeVertikal ) 
				&& 
				StrContains( NameToString( GetAnimNameFromEventAnimInfo(animInfo) ), "_spells" )
				)
			{
				returnData.attackName				= 'nope';
			
				range_name = 'empty_rangeee';
				
				if ( SPGetSpiritualBlade().doingSpecialMeleeVertikal )
				{
					sb_trail = 'trail_heavy_sp';
				}
				else
				{
					//theGame.witcherLog.AddMessage( NameToString( GetAnimNameFromEventAnimInfo(animInfo) ) );
					
					sb_trail = 'trail_heavy_sp_hor';
				}
				
				if ( StrContains( NameToString( GetAnimNameFromEventAnimInfo(animInfo) ), "_70ms_" ) )
				{
					SPGetSpiritualBlade().PlayTrailLongTimerSet( sb_trail, 0.25 );
				}
				else
				{
					if ( GetAnimNameFromEventAnimInfo(animInfo) == 'man_npc_longsword_attack_h_02_lp_spells' )
					{
						SPGetSpiritualBlade().PlayTrailLongTimerSet( sb_trail, 0.3 );
					}
					else
					if ( GetAnimNameFromEventAnimInfo(animInfo) == 'man_npc_longsword_attack_h_05_rp_spells' )
					{
						SPGetSpiritualBlade().PlayTrailLongTimerSet( sb_trail, 0.3 );
					}
					else
					if ( GetAnimNameFromEventAnimInfo(animInfo) == 'man_npc_sword_2hand_attack_l_1_spells' )
					{
						SPGetSpiritualBlade().PlayTrailLongTimerSet( sb_trail, 0.05 );
					}
					else
					{
						SPGetSpiritualBlade().PlayTrailLongTimerSet( sb_trail, 0.0 );
					}
				}
				
				if ( SPGetSpiritualBlade().doingSpecialMeleeHorizontal ) 
				{
					if ( StrContains( NameToString( GetAnimNameFromEventAnimInfo(animInfo) ), "_70ms_" ) )
					{
						SPGetSpiritualBlade().AddTimer('playWhooshSoundL', 0.23 / thePlayer.GetAnimationTimeMultiplier() );
					}
					else
					{
						SPGetSpiritualBlade().SoundEvent("monster_golem_cmb_swoosh_light");
					}
				}
				else
				if ( SPGetSpiritualBlade().doingSpecialMeleeVertikal ) 
				{
					if ( StrContains( NameToString( GetAnimNameFromEventAnimInfo(animInfo) ), "_70ms_" ) )
					{
						SPGetSpiritualBlade().AddTimer('playWhooshSound', 0.23 / thePlayer.GetAnimationTimeMultiplier() );
					}
					else
					{
						SPGetSpiritualBlade().SoundEvent("monster_golem_cmb_swoosh_medium");
					}
				}
				//SPGetSpiritualBlade().AddTimer('playWhooshSound', 0.0 / thePlayer.GetAnimationTimeMultiplier() );
			}
			else
			if ( SPGetSpiritualBlade().specialCharge )
			{
				range_name = 'empty_rangeee';
				returnData.attackName				= '';
			
				SPGetSpiritualBlade().PlayTrailLong( 'trail_heavy_sp2' );
				
				SPGetSpiritualBlade().SoundEvent("monster_golem_cmb_swoosh_light");
				SPGetSpiritualBlade().SoundEvent("monster_golem_cmb_swoosh_light");
			}
			else
			if ( SPGetSpiritualBlade().groundHit && StrContains( NameToString( GetAnimNameFromEventAnimInfo(animInfo) ), "_spells" ) )
			{
				range_name = 'empty_rangeee';
				returnData.attackName				= '';
				
				SPGetSpiritualBlade().OnGroundHitStart( returnData, animInfo );
				SPGetSpiritualBlade().PlayTrail('trail_heavy');
				SPGetSpiritualBlade().PlayEffect('appear_blink_hit_final');
			}
			else
			if ( SPGetSpiritualBlade().fastSlashes )
			{
				if ( StrContains( NameToString( GetAnimNameFromEventAnimInfo(animInfo) ), "_spells" ) )
				{
					range_name = 'empty_rangeee';
					returnData.attackName				= '';
					/*
					returnData.attackName				= 'attack_light';
					returnData.hitReactionType 		= 2; 
					returnData.soundAttackType 		= 'wpn_slice';	
					if ( GetAnimNameFromEventAnimInfo(animInfo) == 'man_npc_longsword_attack_h_01_lp_spells' )
					{
						returnData.Can_Parry_Attack 		= true; 		
						returnData.canBeDodged 			= true;
					}
					else
					{
						returnData.Can_Parry_Attack 		= false; 		
						returnData.canBeDodged 			= false;
					}
					*/
					
					if ( StrContains( NameToString( GetAnimNameFromEventAnimInfo(animInfo) ), "_spells" ) && GetAnimNameFromEventAnimInfo(animInfo) != 'man_geralt_sword_attack_fast_back_1_rp_40ms_spells' )
					{
						if ( GetAnimNameFromEventAnimInfo(animInfo) == 'man_geralt_sword_attack_fast_8_rp_40ms_spells' )
						{
							SPGetSpiritualBlade().PlayTrailLongTimerSet( 'trail_heavy_slash', 0.05 );
						}
						else
						{
							SPGetSpiritualBlade().PlayTrailLong( 'trail_heavy_slash' );
						}
					
					}
					//else
					//{
					//	SPGetSpiritualBlade().PlayTrailLongTimerSet( 'trail_heavy_sp2', 0.15 );
					//}
					SPGetSpiritualBlade().SoundEvent("monster_golem_cmb_swoosh_light");
				}
			}
			else
			if ( data.attackName == 'attack_light_special' )
			{
				range_name = 'runeword2_light';
				SPGetSpiritualBlade().PlayTrailLong( 'light_trail_extended_fx' );
			}
			else
			if ( data.attackName == 'attack_heavy_special' )
			{
				range_name = 'runeword2_heavy';
				SPGetSpiritualBlade().PlayTrailLong( 'heavy_trail_extended_fx' );
				SPGetSpiritualBlade().SoundEvent("monster_golem_cmb_swoosh_light");
			}
			else
			if ( StrContains( NameToString( returnData.attackName ), "light" ) )
			{
				SPGetSpiritualBlade().PlayTrail('trail_light');
			}
			else
			if ( StrContains( NameToString( returnData.attackName ), "heavy" ) )
			{
				SPGetSpiritualBlade().PlayTrail('trail_heavy');
			}
			

		
			if ( GetAnimNameFromEventAnimInfo(animInfo) == 'man_geralt_sword_approach_attack_1_spells' )
			{
				//range_name = 'empty_rangeee';
			
			}
			
			if( StrContains( NameToString( GetAnimNameFromEventAnimInfo(animInfo) ), "man_mage_melee" ) )
			{
				//SPGetSpiritualBlade().PlayTrail('trail_heavy_sp');
			}
			else
			//if( returnData.attackName == 'attack_heavy_special' )
			//{
				//SPGetSpiritualBlade().PlayTrail('trail_heavy_sp');
			//}
			//else
			
			if ( SPGetSpiritualBlade().hitsCount == 4 )
			{
				//SPGetSpiritualBlade().PlayTrailLong( 'trail_aeron_long_sp' );
				
				//SPGetSpiritualBlade().AddTimer('deAttachSpecialLongTrail', 0.6 );
				//SPGetSpiritualBlade().AddTimer('resetSpecialLongTrail', 0.5 );
			
			}
			
			
			//theGame.witcherLog.AddMessage("AET_DurationStart"  );
			
			if ( SPGetSpiritualBlade().specialProjectile )
			{
				range_name = 'empty_rangeee';
				returnData.attackName				= '';
				
				SPGetSpiritualBlade().AddTimer('playWhooshSoundSimple', 0.1 / thePlayer.GetAnimationTimeMultiplier() );
			}
			
			
		}
	
		if ( animEventType == AET_DurationEnd )
		{
			if ( SPGetSpiritualBlade().sakura )
			{
				returnData.attackName				= 'nope';
				range_name = 'empty_rangeee';
				
				SPGetSpiritualBlade().OnSakuraDamage( returnData, animInfo );
			}
			else
			if ( ( SPGetSpiritualBlade().doingSpecialMeleeHorizontal || SPGetSpiritualBlade().doingSpecialMeleeVertikal ) 
				&& 
				StrContains( NameToString( GetAnimNameFromEventAnimInfo(animInfo) ), "_spells" )
				)
			{
				returnData.attackName				= 'nope';
				range_name = 'empty_rangeee'; 
			
				if ( GetAnimNameFromEventAnimInfo(animInfo) == 'man_npc_longsword_attack_h_05_rp_spells' )
				{
					SPGetSpiritualBlade().OnSlashPreAttackEventEnd( 0.7, data, animInfo );
				}
				else
				if ( GetAnimNameFromEventAnimInfo(animInfo) == 'man_npc_sword_2hand_attack_l_1_spells' )
				{
					SPGetSpiritualBlade().OnSlashPreAttackEventEnd( 0.9, data, animInfo );
				}
				else
				{
					SPGetSpiritualBlade().OnSlashPreAttackEventEnd( 0.5, data, animInfo );
				}
			}
			else
			if ( SPGetSpiritualBlade().specialCharge )
			{
				range_name = 'empty_rangeee';
				returnData.attackName				= '';
				
				SPGetSpiritualBlade().OnSpecialChargeDamage( returnData, animInfo );
				SPGetSpiritualBlade().AddTimer('deAttachSpecialLongTrail', 0.4f );
			}
			else
			if ( SPGetSpiritualBlade().groundHit && StrContains( NameToString( GetAnimNameFromEventAnimInfo(animInfo) ), "_spells" ) )
			{
				range_name = 'empty_rangeee';
				returnData.attackName				= '';
				
				SPGetSpiritualBlade().OnGroundHitEnd( returnData, animInfo );
			}
			else
			if ( SPGetSpiritualBlade().fastSlashes )
			{
				if ( StrContains( NameToString( GetAnimNameFromEventAnimInfo(animInfo) ), "_spells" ) )
				{
					range_name = 'empty_rangeee';
					returnData.attackName				= '';
					/*
					returnData.attackName				= 'attack_light';
					returnData.hitReactionType 		= 2; 
					returnData.soundAttackType 		= 'wpn_slice';	
					if ( GetAnimNameFromEventAnimInfo(animInfo) == 'man_npc_longsword_attack_h_01_lp_spells' )
					{
						returnData.Can_Parry_Attack 		= true; 		
						returnData.canBeDodged 			= true;
					}
					else
					{
						returnData.Can_Parry_Attack 		= false; 		
						returnData.canBeDodged 			= false;
					}
					*/
					
					SPGetSpiritualBlade().OnFastSlashDamage( returnData, animInfo );
				
					if ( GetAnimNameFromEventAnimInfo(animInfo) == 'man_npc_longsword_attack_h_01_lp_spells' )
					{
						SPGetSpiritualBlade().AddTimer('deAttachSpecialLongTrail', 0.1f );
					}
					else
					{
						SPGetSpiritualBlade().AddTimer('deAttachSpecialLongTrail', 0.05f );
					}
				}
			}
			else
			if ( data.attackName == 'attack_light_special' )
			{
				range_name = 'runeword2_light';
			}
			else
			if ( data.attackName == 'attack_heavy_special' )
			{
				range_name = 'runeword2_heavy';
				SPGetSpiritualBlade().AddTimer('deAttachSpecialLongTrail', 0.1 / thePlayer.GetAnimationTimeMultiplier() );
			}
			
			if ( SPGetSpiritualBlade().specialProjectile )
			{
				range_name = 'empty_rangeee';
				returnData.attackName				= '';
			}
		}
		
		/*
		if ( SPGetSpiritualBlade().bladeGlow == 'moon' || SPGetSpiritualBlade().bladeGlow == 'pulse' )
		{
			returnData.soundAttackType 		= 'wpn_stab';
		}
		*/
	}
	
	
	returnData.rangeName = range_name;
	
	//theGame.witcherLog.AddMessage( returnData.rangeName );
	
	return returnData;
}



function projectile_collision_spells( victim : CGameplayEntity, proj : CProjectileTrajectory, collidingComponent : CComponent ) 
{
	var entity_eff, effect1, effect2		: CEntity;
	var rigidMesh 							: CMeshComponent;
	var speed_pr							: float;
	var effect_on_player					: CEntity;
	var deflect							: bool;
	var casterPos							: Vector;
	

	deflect = false;

	if(collidingComponent)
		victim = (CGameplayEntity)collidingComponent.GetEntity();
	
	if ( victim == thePlayer )
	{
		//GetMagicVigil().set_hit_received( true );
		if( proj.IsStopped() || proj.HasTag( 'spells_custom_projs' ) )
		{
			//theGame.witcherLog.AddMessage("HasTag( 'spells_custom_projs' ) "  );
			return;
		}
		
		if ( GetSummonedShield().active )
		{
			if ( GetMagicAddCombat().animType != ATS_ShieldAttack )
			{
				GetSummonedShield().SetProjectileCaster( ((CEntity) proj.caster) );
			}
			GetSummonedShield().PlayEffect('deflect_projectile');
			GetSummonedShield().SoundEvent("magic_yennefer_q310_spell_03");
			
			speed_pr = 0.2;
			deflect = true;
		}
		else
		if ( GetArdatBow().ardat_bow_active && thePlayer.IsGuarded() )
		{
			GetArdatBow().play_string_effect_guard( 0.5 );
			
			effect1 = theGame.GetEntityByTag('ardat_bow_string_point');
			effect2 = theGame.GetEntityByTag('ardat_bow_string_dummy');
			
			effect1.PlayEffect('guard_hit', proj );
			effect2.PlayEffect('guard_hit', proj );
			
			
			entity_eff = (CEntity)theGame.CreateEntity( getQSSpawner().CommonSpells.quileg_effects, thePlayer.GetWorldPosition() );
			entity_eff.CreateAttachment( proj );
			entity_eff.PlayEffect( 'quileg_burning' );entity_eff.PlayEffect( 'quileg_burning' );
			entity_eff.StopEffect( 'quileg_burning' );
			entity_eff.DestroyAfter(2);
		
			deflect = true;
			speed_pr = 0.2;
		}
		else
		if ( guarding_buffs_spells() )
		{
			if( proj.IsStopped() || proj.HasTag( 'spells_custom_projs' ) )
			{
				//theGame.witcherLog.AddMessage("HasTag( 'spells_custom_projs' ) "  );
				return;
			}
			
			if ( thePlayer.HasBuff( EET_BlackfireShield ) )
			{
				entity_eff = (CEntity)theGame.CreateEntity( getQSSpawner().BlackFireSpells.black_fire_effects, thePlayer.GetWorldPosition() );
				entity_eff.CreateAttachment( proj );
				entity_eff.PlayEffect( 'black_burning' );entity_eff.PlayEffect( 'black_burning' );
				entity_eff.StopEffect( 'black_burning' );
				entity_eff.DestroyAfter(2);
				
				deflect = true;
				speed_pr = 0.1;
			}
			else
			if ( thePlayer.HasBuff( EET_Wintershield ) )
			{
				entity_eff = (CEntity)theGame.CreateEntity( getQSSpawner().CommonSpells.wintersouls_effects, thePlayer.GetWorldPosition() );
				entity_eff.CreateAttachment( proj );
				entity_eff.PlayEffect( 'wintersouls_burning' );entity_eff.PlayEffect( 'wintersouls_burning' );
				entity_eff.StopEffect( 'wintersouls_burning' );
				entity_eff.DestroyAfter(2);
				
				deflect = true;
				speed_pr = 0.1;
			}
			else
			if ( thePlayer.HasBuff( EET_Energyshield ) )
			{
				effect_on_player = SpellsCreateFXEntityAtBoneTemp( getQSSpawner().EnergySpells.spells_energy_effects, 'torso', true, thePlayer );
				effect_on_player.PlayEffect('energy_lightning', proj );
				effect_on_player.DestroyAfter(3);
				
				proj.SoundEvent("sign_yrden_shock_activate");
				
				speed_pr = 0.7;
				deflect = true;
			}
			else
			if ( thePlayer.HasBuff( EET_QuilegShield ) )
			{
				entity_eff = (CEntity)theGame.CreateEntity( getQSSpawner().CommonSpells.quileg_effects, thePlayer.GetWorldPosition() );
				entity_eff.CreateAttachment( proj );
				entity_eff.PlayEffect( 'quileg_burning' );entity_eff.PlayEffect( 'quileg_burning' );
				entity_eff.StopEffect( 'quileg_burning' );
				entity_eff.DestroyAfter(2);
				
				deflect = true;
				speed_pr = 0.1;
			}
		}
		else
		if ( GetMagicVigil().is_inside_energy )
		{
			effect_on_player = SpellsCreateFXEntityAtBoneTemp( getQSSpawner().EnergySpells.spells_energy_effects, 'torso', true, thePlayer );
			effect_on_player.PlayEffect('energy_lightning', proj );
			effect_on_player.DestroyAfter(3);
			
			proj.SoundEvent("sign_yrden_shock_activate");
		
			deflect = true;
			speed_pr = 0.3;
		}
		else
		if ( theGame.GetEntityByTag('quen_sphere_fists') )
		{
			theGame.GetEntityByTag('quen_sphere_fists').PlayEffect('yrden_shock_activate', proj );
			proj.SoundEvent("sign_yrden_shock_activate");
			deflect = true;
			speed_pr = 0.3;
		}
		else
		if ( theGame.GetEntityByTag('xbow_energy') )
		{
			theGame.GetEntityByTag('xbow_energy').PlayEffect('yrden_shock_activate', proj );
			proj.SoundEvent("sign_yrden_shock_activate");
			deflect = true;
			speed_pr = 0.3;
		}
		
			
		if ( deflect )
		{
			proj.StopProjectile();
			
			rigidMesh = (CMeshComponent)proj.GetComponentByClassName('CRigidMeshComponent');
			
			if ( rigidMesh )
			{
				rigidMesh.SetEnabled( true );
			}
			else
			{
				proj.bounceOfVelocityPreserve = speed_pr;
				proj.BounceOff(VecRand2D(),proj.GetWorldPosition());
				proj.Init(thePlayer);
			}
		}
	}
}


function take_damage_function_spells( action : W3DamageAction )
{
	var return_dmg, add_action, add_action2				: W3DamageAction;
	var damage_val, dmg_red, dmg_taken					: float;
	var effect, effect_on_player						: CEntity;
	var totalDmg, addDmg, currentDmg, addDmg2           : float;
	var monsterCategory 								: EMonsterCategory;
	var tmpName 										: name;
	var tmpBool 										: bool;
	var crit_chance										: float;
	var bonePosition									: Vector;
	var boneRotation, rotation							: EulerAngles;
	var dummyarray										: array <CEntity>;
	var abs 											: array<name>;
	var dm 												: CDefinitionsManagerAccessor;
	var z 												: int;
	var targets											: array< CGameplayEntity >;
	var dmg_incr										: float;
	var text											: string;
	var hudModuleDamageType 							: EFloatingValueType;


	if( GetMagicAddCombat().active && GetMagicAddCombat().GetCurrentStateName() == 'Magic_AdditionalCombat_Blades' )
	{
		if ( action.victim == thePlayer && action.IsActionMelee() && ((W3Action_Attack) action).IsParried() )
		{
			GetMagicAddCombat().r_blade.PlayEffect( 'sparks' );
		}
	}
	
	processSpiritualDamage( action );

	if ( action.victim == thePlayer && GetSummonedShield().active && action.IsActionWitcherSign() )
	{
		if ( GetMagicAddCombat().animType != ATS_ShieldAttack )
		{
			GetSummonedShield().SetProjectileCaster( ((CActor) action.attacker) );
		}
		GetSummonedShield().PlayEffect('deflect_projectile');
		GetSummonedShield().SoundEvent("magic_yennefer_q310_spell_03");
		
		action.processedDmg.vitalityDamage = 0;
	}
	
	if ( action.victim == thePlayer 
		&& action.IsActionMelee() 
		&& SPGetIceBlade_1() 
		&& is_holding_sword_spells() 
		&& ( ((W3Action_Attack) action).IsParried() || ((W3Action_Attack) action).IsCountered() )
		&& !GetSummonedShield().active
		)
	{
		SPGetIceBlade_1().PlayEffect( 'ice_sparks' );
		//SPGetIceBlade_1().PlayEffect( 'ice_slash' );
	}
	
	if ( action.victim == thePlayer && ( action.IsActionMelee() || action.IsActionRanged() || action.IsActionWitcherSign() || action.IsActionEnvironment() ) && !action.IsDoTDamage() )
	{
		//GetMagicVigil().set_hit_received( true );
		
		
		if ( ( ((W3Action_Attack) action).IsParried() || ((W3Action_Attack) action).IsCountered() ) && GetSummonedShield() )
		{
			if ( ((W3Action_Attack) action).IsParried() )
			{
				GetSummonedShield().SetParryActor( ((CActor) action.attacker) );
			}
			else
			{
				GetSummonedShield().SetCounterActor( ((CActor) action.attacker) );
				((CActor) action.attacker).AddEffectDefault(EET_CounterStrikeHit, thePlayer, 'ReflexParryPerformed');
				//theGame.witcherLog.AddMessage("<font size=\"40\">" + "EET_CounterStrikeHit " + "</font>"  );
			}
			
			GetSummonedShield().PlayEffect('heavy_block');
			GetSummonedShield().PlayEffect('hit_glow');
			GetSummonedShield().SoundEvent("cmb_imlerith_shield_impact");
			
			action.processedDmg.vitalityDamage = 0;
		}
		
		if ( ( ((W3Action_Attack) action).IsParried() || ((W3Action_Attack) action).IsCountered() ) && GetArdatBow().ardat_bow_active )
		{
			GetArdatBow().play_string_effect_guard( 0.7 );
			action.processedDmg.vitalityDamage = 0;
			
			if ( ((W3Action_Attack) action).IsParried() )
			{
				theGame.GetEntityByTag('ardat_bow_middle_point').PlayEffect('parry_hit');
				theGame.GetEntityByTag('ardat_bow_middle_point').PlayEffect('parry_hit2');
			}
		}
	
		if ( ((CActor) action.attacker).HasBuff( EET_CurseOfAssassin ) )
		{
			//theGame.witcherLog.AddMessage("damage_taken  = " + action.processedDmg.vitalityDamage );
			
			action.processedDmg.vitalityDamage -= action.processedDmg.vitalityDamage * ( get_spellpower_spells( true ) * get_spellpower_mult() * 0.5 );
			
			//theGame.witcherLog.AddMessage("damage_taken left  = " + action.processedDmg.vitalityDamage );
			//theGame.witcherLog.AddMessage("damage_taken %%%%%  = " + ( get_spellpower_spells( true ) * get_spellpower_mult() * 0.5 ) );
		}
	
	
		if ( GetMagicVigil().is_inside_energy || GetMagicVigil().is_inside_veil )
		{
			dmg_taken = action.processedDmg.vitalityDamage;
			dmg_red = dmg_taken * get_spellpower_spells( true ) * get_spellpower_mult();
			dmg_red += dmg_red * get_shields_red_damage(); 
			
			action.processedDmg.vitalityDamage -= dmg_red;
			action.SetHitAnimationPlayType(EAHA_ForceNo);
			action.SetCanPlayHitParticle( false );
		}
		
		if ( guarding_buffs_spells() )
		{
			if ( action.IsActionMelee() && action.processedDmg.vitalityDamage >0 )
			{
				damage_val = ( action.processedDmg.vitalityDamage * ( get_spellpower_spells( true ) * get_spellpower_mult() ) );
				damage_val = ClampF(damage_val, 0, ( action.processedDmg.vitalityDamage ) ); 
				damage_val += damage_val * get_shields_ret_damage();
				
				return_dmg =  new W3DamageAction in theGame.damageMgr;
				return_dmg.Initialize( thePlayer, action.attacker, NULL, thePlayer.GetName()+"_sign", EHRT_Heavy, CPS_Undefined, false, false, true, false);
				return_dmg.SetProcessBuffsIfNoDamage(true);
				return_dmg.SetHitAnimationPlayType(EAHA_Default);
			
				if ( thePlayer.HasBuff( EET_BlackfireShield ) )
				{
					return_dmg.AddDamage( theGame.params.DAMAGE_NAME_ELEMENTAL, sp_elem_dmg_mod() * damage_val*0.5 );
					return_dmg.AddDamage( theGame.params.DAMAGE_NAME_FIRE, sp_fire_dmg_mod() * 	 	damage_val*0.5 );
					
					effect = SpellsCreateFXEntityAtPelvisTemp( getQSSpawner().BlackFireSpells.black_fire_effects, true, ((CActor) action.attacker) );
					effect.PlayEffect( 'black_flame' );
					effect.PlayEffect( 'black_shield_hit_actor_sound' );
					effect.StopEffect( 'black_shield_hit_actor_sound' );
					effect.DestroyAfter(5);
					
					effect_on_player = SpellsCreateFXEntityAtPelvisTemp( getQSSpawner().BlackFireSpells.black_fire_effects, true, thePlayer );
					effect_on_player.PlayEffect( 'black_shield_hit' );
					effect.DestroyAfter(3);
				}
				else
				if ( thePlayer.HasBuff( EET_Wintershield ) )
				{
					return_dmg.AddDamage( theGame.params.DAMAGE_NAME_FROST, sp_frost_dmg_mod() * damage_val );
					
					if( RandF() <= ( get_spellpower_spells( true ) * 0.1 ) )
					{
						return_dmg.AddEffectInfo( EET_Frozen, get_spellpower_spells( true ) *1.5 );
					}
					else 
					{
						return_dmg.AddEffectInfo( EET_SlowdownFrost, 2.5 );
					}
					
					effect = SpellsCreateFXEntityAtPelvisTemp( getQSSpawner().CommonSpells.wintersouls_effects, true, ((CActor) action.attacker) );
					effect.PlayEffect( 'winter_shield_flame' );
					effect.PlayEffect( 'winter_shield_hit_actor_sound' );
					effect.StopEffect( 'winter_shield_hit_actor_sound' );
					effect.DestroyAfter(5);
					
					effect_on_player = SpellsCreateFXEntityAtPelvisTemp( getQSSpawner().CommonSpells.wintersouls_effects, true, thePlayer );
					effect_on_player.PlayEffect( 'winter_shield_hit' );
					effect.DestroyAfter(3);
					
					((CActor) action.attacker).OnAardHit( NULL );
				}
				else
				if ( thePlayer.HasBuff( EET_Energyshield ) )
				{
					return_dmg.AddDamage( theGame.params.DAMAGE_NAME_SHOCK, sp_shock_dmg_mod() * damage_val );
					
					effect = SpellsCreateFXEntityAtPelvisTemp( getQSSpawner().EnergySpells.energy_sword_hit, true, ((CActor) action.attacker) );
					effect.PlayEffect( 'energy_hit_effect1' );
					effect.SoundEvent("sign_yrden_shock_activate");
					effect.DestroyAfter(5);
					
					effect_on_player = SpellsCreateFXEntityAtBoneTemp( getQSSpawner().EnergySpells.spells_energy_effects, 'torso', true, thePlayer );
					effect_on_player.PlayEffect('energy_lightning', effect );
					effect.DestroyAfter(3);
				}
				else
				if ( thePlayer.HasBuff( EET_QuilegShield ) )
				{
					return_dmg.AddDamage( theGame.params.DAMAGE_NAME_FIRE, sp_fire_dmg_mod() * damage_val );
					
					effect = SpellsCreateFXEntityAtPelvisTemp( getQSSpawner().CommonSpells.quileg_effects, true, ((CActor) action.attacker) );
					effect.PlayEffect( 'flame' );
					effect.PlayEffect( 'quileg_shield_hit_actor_sound' );
					effect.StopEffect( 'quileg_shield_hit_actor_sound' );
					effect.DestroyAfter(5);
					
					effect_on_player = SpellsCreateFXEntityAtPelvisTemp( getQSSpawner().CommonSpells.quileg_effects, true, thePlayer );
					effect_on_player.PlayEffect( 'quileg_shield_hit' );
					effect.DestroyAfter(3);
					
					((CActor) action.attacker).OnIgniHit( NULL );
				}
				
				
				if ( spells_can_dismember( ((CActor) action.attacker) ) )
				{
					return_dmg.SetForceExplosionDismemberment();
				}
				
				theGame.damageMgr.ProcessAction( return_dmg );
				delete return_dmg;
			}
			
			action.SetHitAnimationPlayType(EAHA_ForceNo);
			action.SetCanPlayHitParticle( false );
			
			/*	
			action.processedDmg.vitalityDamage = 
				MinF( action.processedDmg.vitalityDamage - ( action.processedDmg.vitalityDamage * ( get_spellpower_spells( false, S_Magic_4 ) * get_spellpower_mult() ) ),
				thePlayer.GetMaxHealth()*0.2 );
			*/

			dmg_taken = action.processedDmg.vitalityDamage;
			dmg_red = dmg_taken * get_spellpower_spells( true ) * get_spellpower_mult();
			dmg_red += dmg_red * get_shields_red_damage(); 
			
			action.processedDmg.vitalityDamage -= dmg_red;
			
			action.processedDmg.vitalityDamage = MinF( action.processedDmg.vitalityDamage, thePlayer.GetMaxHealth()*0.25 );
				
		}
		else 		
		{
			if ( action.processedDmg.vitalityDamage > 0 && action.GetHitAnimationPlayType() != EAHA_ForceNo )
			{
				if ( GetMagicVigil().is_in_custom_anim )
				{
					//theGame.witcherLog.AddMessage("damage_taken is_in_custom_anim");
				}
				
				GetMagicVigil().damage_taken( ((CActor) action.attacker), action );
			}
		}
		
		/// process_post_damage_spell_encounters +++ 
		//ProcessPostHitByEnemies_spells( action );	debug_spells 
		/// process_post_damage_spell_encounters ---
		
		if ( action.processedDmg.vitalityDamage > 0 )
		{
			//theGame.witcherLog.AddMessage("damage_taken = " + action.processedDmg.vitalityDamage );
			//action.processedDmg.vitalityDamage = 2;		// debug_spells
		}
	}
	
	if ( action.attacker == thePlayer )
	{
		if ( action.GetInstantKillFloater() )
		{
			hudModuleDamageType = EFVT_InstantDeath;
		}
		else if ( action.IsCriticalHit() )
		{
			hudModuleDamageType = EFVT_Critical;
		}
		else
		{
			hudModuleDamageType = EFVT_None;
		}			
	
		if ( action.IsActionMelee() && SPGetIceBlade_1() && is_holding_sword_spells() && !((W3Action_Attack) action).WasDodged() )
		{
			effect = SpellsCreateFXEntityAtPelvisTemp( getQSSpawner().CommonSpells.explosions, true, ((CActor) action.victim) );
			effect.PlayEffect( 'ice_sparks' );
			effect.DestroyAfter(5);
		}
		
		if ( ((CActor) action.victim).HasTag('m_spells_melt_red_1') && action.IsActionMelee() )
		{
			theGame.GetMonsterParamsForActor( ((CActor) action.victim), monsterCategory, tmpName, tmpBool, tmpBool, tmpBool);
			if ( monsterCategory != MC_Specter && monsterCategory != MC_Vampire )
			{
				dmg_incr = 0;
				if( ((CActor) action.victim).HasTag('m_spells_melt_red_1') 	) 	{ dmg_incr += 4; }
				if( ((CActor) action.victim).HasTag('m_spells_melt_red_2') 	) 	{ dmg_incr += 4; }
				if( ((CActor) action.victim).HasTag('m_spells_melt_red_3') 	) 	{ dmg_incr += 4; }
				if( ((CActor) action.victim).HasTag('m_spells_melt_red_4') 	) 	{ dmg_incr += 4; }
				if( ((CActor) action.victim).HasTag('m_spells_melt_red_5') 	) 	{ dmg_incr += 4; }
				if( ((CActor) action.victim).HasTag('m_spells_melt_red_6') 	) 	{ dmg_incr += 4; }
				if( ((CActor) action.victim).HasTag('m_spells_melt_red_7') 	) 	{ dmg_incr += 4; }
				if( ((CActor) action.victim).HasTag('m_spells_melt_red_8') 	) 	{ dmg_incr += 4; }
				if( ((CActor) action.victim).HasTag('m_spells_melt_red_9') 	) 	{ dmg_incr += 4; }
				if( ((CActor) action.victim).HasTag('m_spells_melt_red_10') ) 	{ dmg_incr += 4; }
				
				text += "Increase = " + dmg_incr;
				text += "<br/>";
				if(	((CActor) action.victim).UsesEssence() )
				{	
					text += "DMG ORIGINAL = ";
					text += action.processedDmg.essenceDamage;
					
					action.processedDmg.essenceDamage += action.processedDmg.essenceDamage * dmg_incr / 100;
					
					text += "<br/>";
					text += "DMG POST = ";
					text += action.processedDmg.essenceDamage;
				}
				else
				{
					text += "DMG ORIGINAL = ";
					text += action.processedDmg.vitalityDamage;
					
					action.processedDmg.vitalityDamage += action.processedDmg.vitalityDamage * dmg_incr / 100;
					
					text += "<br/>";
					text += "DMG POST = ";
					text += action.processedDmg.vitalityDamage;
				}
				//theGame.GetGuiManager().ShowNotification( text, 10000 );
			}
		}
	
		if ( ((CActor) action.victim).HasTag('m_spells_acid_red_1') && action.IsActionMelee() )
		{
			theGame.GetMonsterParamsForActor( ((CActor) action.victim), monsterCategory, tmpName, tmpBool, tmpBool, tmpBool);
			if ( monsterCategory == MC_Relic || monsterCategory == MC_Troll || monsterCategory == MC_Magicals  )
			{
				dmg_incr = 0;
				if( ((CActor) action.victim).HasTag('m_spells_acid_red_1') ) { dmg_incr += 5; }
				if( ((CActor) action.victim).HasTag('m_spells_acid_red_2') ) { dmg_incr += 5; }
				if( ((CActor) action.victim).HasTag('m_spells_acid_red_3') ) { dmg_incr += 5; }
				if( ((CActor) action.victim).HasTag('m_spells_acid_red_4') ) { dmg_incr += 5; }
				if( ((CActor) action.victim).HasTag('m_spells_acid_red_5') ) { dmg_incr += 5; }
				if( ((CActor) action.victim).HasTag('m_spells_acid_red_6') ) { dmg_incr += 5; }
				if( ((CActor) action.victim).HasTag('m_spells_acid_red_7') ) { dmg_incr += 5; }
				if( ((CActor) action.victim).HasTag('m_spells_acid_red_8') ) { dmg_incr += 5; }
				
				if(	((CActor) action.victim).UsesEssence() )
				{	
					text += "DMG ORIGINAL = ";
					text += action.processedDmg.essenceDamage;
					
					action.processedDmg.essenceDamage += action.processedDmg.essenceDamage * dmg_incr / 100;
					
					text += "<br/>";
					text += "DMG POST = ";
					text += action.processedDmg.essenceDamage;
				}
				else
				{
					text += "DMG ORIGINAL = ";
					text += action.processedDmg.vitalityDamage;
					
					action.processedDmg.vitalityDamage += action.processedDmg.vitalityDamage * dmg_incr / 100;
					
					text += "<br/>";
					text += "DMG POST = ";
					text += action.processedDmg.vitalityDamage;
				}
				//theGame.GetGuiManager().ShowNotification( text, 10000 );
			}
		}
	
	
		if ( action.IsActionMelee() && action.DealsAnyDamage() )
		{
			if ( GetMagicVigil().is_inside_energy && is_holding_sword_spells() )
			{
				effect = SpellsCreateFXEntityAtPelvisTemp( getQSSpawner().EnergySpells.energy_sword_hit, true, ((CActor) action.victim) );
				effect.PlayEffect( 'energy_hit_effect1' );
				effect.SoundEvent("sign_yrden_shock_activate");
				effect.DestroyAfter(5);
				
				totalDmg = action.GetDamageDealt();
				
				action.SetUnderwaterDisplayDamageHack();
				
				//theGame.witcherLog.AddMessage("DAMAGE 0  " + (string)totalDmg );
				addDmg = totalDmg * get_spellpower_spells( true ) * get_imbued_swords_mult();
				//theGame.witcherLog.AddMessage("DAMAGE  " + (string)addDmg );
				
				add_action = new W3DamageAction in theGame.damageMgr;
				add_action.Initialize(thePlayer,((CActor) action.victim),thePlayer,thePlayer.GetName(),EHRT_None,CPS_Undefined,false,false,true,false);
				add_action.SetProcessBuffsIfNoDamage(true);
				add_action.SetUnderwaterDisplayDamageHack();
				add_action.AddDamage( theGame.params.DAMAGE_NAME_SHOCK, sp_shock_dmg_mod() * addDmg );
				
				if ( spells_can_dismember( ((CActor) action.victim) ) )
				{
					add_action.SetForceExplosionDismemberment();
				}
				
				theGame.damageMgr.ProcessAction( add_action );
				
				((CActor) action.victim).ShowFloatingValue( hudModuleDamageType, action.GetDamageDealt() + add_action.GetDamageDealt(), false );
				
				delete add_action;
			}
			else if ( GetMagicVigil().is_inside_veil && is_holding_sword_spells() )
			{
				effect = SpellsCreateFXEntityAtPelvisTemp( getQSSpawner().GraveWardenSpells.grave_warden_effects, true, ((CActor) action.victim) );
				effect.PlayEffect( 'flame_short_cut' );
				effect.DestroyAfter(5);
			
				action.SetUnderwaterDisplayDamageHack();
				
				totalDmg = action.GetDamageDealt();
				addDmg = totalDmg * get_spellpower_spells( true ) * get_imbued_swords_mult();
				
				theGame.GetMonsterParamsForActor( ((CActor) action.victim), monsterCategory, tmpName, tmpBool, tmpBool, tmpBool);
				if ( monsterCategory == MC_Specter || monsterCategory == MC_Vampire || monsterCategory == MC_Cursed  )
				{
					addDmg *= 1.10;
				}
				
				add_action2 = new W3DamageAction in theGame.damageMgr;
				add_action2.Initialize(thePlayer,((CActor) action.victim),thePlayer,thePlayer.GetName(),EHRT_None,CPS_Undefined,false,false,true,false);
				add_action2.SetProcessBuffsIfNoDamage(true);
				add_action2.SetUnderwaterDisplayDamageHack();
				add_action2.AddDamage( theGame.params.DAMAGE_NAME_DIRECT, sp_direct_dmg_mod() * addDmg );
				
				theGame.damageMgr.ProcessAction( add_action2 );
				
				((CActor) action.victim).ShowFloatingValue( hudModuleDamageType, action.GetDamageDealt() + add_action2.GetDamageDealt(), false );
				
				delete add_action2;
			}
			else if ( thePlayer.HasBuff( EET_LukatielSword ) && is_holding_sword_spells() )
			{
				action.SetUnderwaterDisplayDamageHack();
			
				add_action = new W3DamageAction in theGame.damageMgr;
				add_action.Initialize(thePlayer,((CActor) action.victim),thePlayer,thePlayer.GetName(),EHRT_None,CPS_Undefined,false,false,true,false);
				add_action.SetProcessBuffsIfNoDamage(true);
				add_action.SetUnderwaterDisplayDamageHack();
				
				totalDmg = action.GetDamageDealt();
				addDmg = totalDmg * get_spellpower_spells_signs() * get_imbued_swords_mult();
				//theGame.witcherLog.AddMessage("additional damage  " + (string)addDmg );
				if ( thePlayer.GetStat( BCS_Focus ) >= 2.0f ) 
				{
					addDmg += addDmg * 0.1;
					//theGame.witcherLog.AddMessage("additional damage final  " + (string)addDmg );
				}
				//theGame.witcherLog.AddMessage("SPELLPOWER  " + (string)get_spellpower_spells_signs() );
				
				switch( GetWitcherPlayer().GetEquippedSign() )
				{
					case ST_Aard:
						{
							if ( RandF() <= 0.1 )
							{
								add_action.AddEffectInfo( EET_KnockdownTypeApplicator );
							}
							add_action.AddDamage( theGame.params.DAMAGE_NAME_FORCE, sp_force_dmg_mod() * addDmg );
							
							effect = SpellsCreateFXEntityAtPelvisTemp( getQSSpawner().SwordRingSpells.sword_ring_small_effects, true, ((CActor) action.victim) );
							effect.PlayEffect( 'aard_sword_hit' );
							effect.SoundEvent("cmb_wildhunt_boss_weapon_swoosh");
							effect.DestroyAfter(5);
						}
						break;
					case ST_Axii:
						{
							if ( RandF() <= 0.2 )
							{
								((W3Action_Attack) add_action).SetApplyBuffsIfParried(true);
								add_action.AddEffectInfo( EET_SlowdownFrost, 3 );
							}
							add_action.AddDamage( theGame.params.DAMAGE_NAME_FROST, sp_frost_dmg_mod() * addDmg );
							
							effect = SpellsCreateFXEntityAtPelvisTemp( getQSSpawner().CommonSpells.wintersouls_effects, true, ((CActor) action.victim) );
							/*if ( thePlayer.GetStat( BCS_Focus ) >= 2.0f ) 
							{
								effect.PlayEffect( 'wintersouls_flame' );
							}
							else*/
							{
								effect.PlayEffect( 'wintersouls_flame_cut' );
							}
							effect.PlayEffect( 'winter_shield_hit_actor_sound' );
							effect.StopEffect( 'winter_shield_hit_actor_sound' );
							effect.DestroyAfter(5);
							
							((CActor) action.victim).OnAardHit( NULL );
						}
						break;
					case ST_Igni:
						{
							add_action.AddDamage( theGame.params.DAMAGE_NAME_FIRE, sp_fire_dmg_mod() * addDmg  );
							
							if ( RandF() <= 0.1 )
							{
								add_action.AddEffectInfo( EET_Burning, 1 );
							}
							else
							{
								//((CActor) action.victim).AddTimer('Runeword1DisableFireFX', 0.5f);
								//((CActor) action.victim).PlayEffect('critical_burning');
								/*if ( thePlayer.GetStat( BCS_Focus ) >= 2.0f ) 
								{
									((CActor) action.victim).PlayEffect('fire_hit');
								}
								else*/
								{
									effect = SpellsCreateFXEntityAtPelvisTemp( getQSSpawner().CommonSpells.swordless_hits, true, ((CActor) action.victim) );
									effect.PlayEffect( 'igni_slash_hit' );
									effect.DestroyAfter(5);
								}
								
								effect = SpellsCreateFXEntityAtPelvisTemp( getQSSpawner().CommonSpells.wintersouls_effects, true, ((CActor) action.victim) );
								effect.PlayEffect( 'winter_shield_hit_actor_sound' );
								effect.StopEffect( 'winter_shield_hit_actor_sound' );
								effect.DestroyAfter(5);
							}
							
							((CActor) action.victim).OnIgniHit( NULL );
						}
						break;
					case ST_Yrden:
						{
							add_action.AddDamage( theGame.params.DAMAGE_NAME_SHOCK, sp_shock_dmg_mod() * addDmg );
							
							effect = SpellsCreateFXEntityAtPelvisTemp( getQSSpawner().SwordRingSpells.sword_ring_small_effects, true, ((CActor) action.victim) );
							effect.PlayEffect( 'yrden_shock_cut' );
							effect.SoundEvent("sign_yrden_shock_activate");
							effect.DestroyAfter(5);
						}
						break;
					case ST_Quen:
						{
							if ( RandF() <= 0.2 )
							{
								((W3Action_Attack) add_action).SetApplyBuffsIfParried(true);
								add_action.AddEffectInfo( EET_Poison, 2 );
							}
							add_action.AddDamage(theGame.params.DAMAGE_NAME_FIRE, sp_fire_dmg_mod() * addDmg * 0.5 );
							add_action.AddDamage(theGame.params.DAMAGE_NAME_POISON, sp_pois_dmg_mod() * addDmg * 0.5 );
							
							effect = SpellsCreateFXEntityAtPelvisTemp( getQSSpawner().CommonSpells.great_swamp_effects, true, ((CActor) action.victim) );
							/*if ( thePlayer.GetStat( BCS_Focus ) >= 2.0f ) 
							{
								effect.PlayEffect( 'flame_from_cone' );
							}
							else*/
							{
								effect.PlayEffect( 'flame_short_cut' );
							}
							effect.DestroyAfter(5);
							
							effect = SpellsCreateFXEntityAtPelvisTemp( getQSSpawner().CommonSpells.wintersouls_effects, true, ((CActor) action.victim) );
							effect.PlayEffect( 'winter_shield_hit_actor_sound' );
							effect.StopEffect( 'winter_shield_hit_actor_sound' );
							effect.DestroyAfter(5);
						}
						break;
					default:		
						break;
				}
				
				if ( spells_can_dismember( ((CActor) action.victim) ) )
				{
					add_action.SetForceExplosionDismemberment();
				}
				
				theGame.damageMgr.ProcessAction( add_action );
				
				((CActor) action.victim).ShowFloatingValue( hudModuleDamageType, action.GetDamageDealt() + add_action.GetDamageDealt(), false );
				
				delete add_action;
			}
		}
		
		if ( action.IsActionMelee() 
			&& GetAssassinChain() 
			&& !GetMagicVigil().is_inside_energy 
			&& !GetMagicVigil().is_inside_veil
			&& thePlayer.GetCurrentStateName() != 'CombatFists'
			&& !thePlayer.HasBuff( EET_LukatielSword )
			&& !((W3Action_Attack) action).WasDodged()
			&& !((W3Action_Attack) action).IsCountered()
			&& !thePlayer.IsGuarded()
			)
		{
			action.SetUnderwaterDisplayDamageHack();
		
			add_action = new W3DamageAction in theGame.damageMgr;
			add_action.Initialize(thePlayer,((CActor) action.victim),thePlayer,thePlayer.GetName(),EHRT_None,CPS_Undefined,false,false,true,false);
			add_action.SetProcessBuffsIfNoDamage(true);
			add_action.SetUnderwaterDisplayDamageHack();
			add_action.SetHitAnimationPlayType(EAHA_ForceNo);
			
			totalDmg = action.GetDamageDealt();
			//addDmg = totalDmg * get_spellpower_spells_signs() * get_imbued_swords_mult();
			addDmg = totalDmg;
			addDmg += addDmg * get_spellpower_spells_signs() * get_spellpower_mult();
			
			((CActor) action.victim).GetBoneWorldPositionAndRotationByIndex( ((W3Action_Attack) action).GetHitBoneIndex(), bonePosition, boneRotation );
			//dummyarray = GetAssassinChain().links;
			//rotation = dummyarray[5].GetWorldRotation();
			rotation = thePlayer.GetInventory().GetItemEntityUnsafe(thePlayer.GetInventory().GetCurrentlyHeldSword()).GetWorldRotation();
	
			theGame.GetMonsterParamsForActor( ((CActor) action.victim), monsterCategory, tmpName, tmpBool, tmpBool, tmpBool);
			
			switch( GetWitcherPlayer().GetEquippedSign() )
			{
				case ST_Aard:
					{
						thePlayer.GatherEntitiesInAttackRange( targets, 'slash_short' );
					
						effect = theGame.CreateEntity( getQSSpawner().CommonSpells.assassin_dodge, bonePosition, rotation );
						effect.PlayEffect('assassin_slash_aard');
						effect.DestroyAfter(3);
					
						if ( monsterCategory != MC_Specter && monsterCategory != MC_Magicals )
						{
							if ( ((W3Action_Attack) action).IsParried() )
							{
								//theGame.GetGuiManager().ShowNotification( "NO DAMAGE" );
								
								add_action.AddDamage( theGame.params.DAMAGE_NAME_DIRECT, get_swords_damage_light() );
							
								if( ((CNewNPC) action.victim).IsShielded( NULL ) )
								{
									((CNewNPC) action.victim).ProcessShieldDestruction();
								}
								
								add_action.AddEffectInfo( EET_Stagger );
								((CActor) action.victim).SoundEvent("cmb_play_hit_heavy");
							}
							else
							{
								//add_action.AddDamage( theGame.params.DAMAGE_NAME_DIRECT, sp_direct_dmg_mod() * addDmg );
							}
							
							if ( RandF() <= 0.2 )
							{
								effect = theGame.CreateEntity( getQSSpawner().CommonSpells.assassin_dodge, bonePosition, rotation );
								effect.PlayEffect('assassin_slash_aard_red');
								effect.DestroyAfter(3);
								
								add_action.AddEffectInfo( EET_Bleeding, 3 );
								
								effect.SoundEvent("cmb_play_ger_stab_in");
							}
							else
							{
							}
						}
						else if ( !targets.Contains( ((CActor) action.victim) ) )
						{
							action.SetWasDodged();
							action.SetHitAnimationPlayType(EAHA_ForceNo);
							action.SetCanPlayHitParticle( false );
							action.ClearEffects();
							action.ClearDamage();
							action.processedDmg.vitalityDamage = 0;
							action.processedDmg.essenceDamage = 0;
						}
					}
					break;
				case ST_Axii:
					{
						if ( !((W3Action_Attack) action).IsParried() )
						{
							effect = theGame.CreateEntity( getQSSpawner().CommonSpells.assassin_dodge, bonePosition, rotation );
							effect.PlayEffect('assassin_slash_axii');
							effect.DestroyAfter(3);
							
							effect = SpellsCreateFXEntityAtPelvisTemp( getQSSpawner().CommonSpells.permafrost_effects, true, ((CActor) action.victim) );
							effect.PlayEffect( 'flame_from_cone_short' );
							effect.DestroyAfter(5);
							
							effect = theGame.CreateEntity( getQSSpawner().CommonSpells.assassin_dodge, ((CActor) action.victim).GetWorldPosition());
							effect.SoundEvent("magic_eredin_meteorite_marker_loop_start");
							effect.DestroyAfter(0.5);
							
							thePlayer.GatherEntitiesInAttackRange( targets, 'slash_short' );
							if ( !targets.Contains( ((CActor) action.victim) ) )
							{
								action.processedDmg.vitalityDamage *= 0.5;
								action.processedDmg.essenceDamage *= 0.5;
								add_action.AddDamage( theGame.params.DAMAGE_NAME_FROST, sp_frost_dmg_mod() * addDmg * 0.5 );
							}
							
							
							if ( RandF() <= 0.2 )
							{
								add_action.AddEffectInfo( EET_SlowdownFrost, 3 );
								
								effect = SpellsCreateFXEntityAtPelvisTemp( getQSSpawner().CommonSpells.wintersouls_effects, true, ((CActor) action.victim) );
								effect.PlayEffect( 'wintersouls_flame_cut' );
								effect.PlayEffect( 'winter_shield_hit_actor_sound' );
								effect.StopEffect( 'winter_shield_hit_actor_sound' );
								effect.DestroyAfter(5);
							}
							
							((CActor) action.victim).OnAardHit( NULL );
						}
						else
						{
							GetAssassinChain().forceDecrease();
						}
					}
					break;
				case ST_Igni:
					{
						if ( !((W3Action_Attack) action).IsParried() )
						{
							effect = theGame.CreateEntity( getQSSpawner().CommonSpells.assassin_dodge, bonePosition, rotation );
							effect.PlayEffect('assassin_slash_igni');
							effect.DestroyAfter(3);
							
							thePlayer.GatherEntitiesInAttackRange( targets, 'slash_short' );
							if ( !targets.Contains( ((CActor) action.victim) ) )
							{
								action.processedDmg.vitalityDamage *= 0.5;
								action.processedDmg.essenceDamage *= 0.5;
								add_action.AddDamage( theGame.params.DAMAGE_NAME_FIRE, sp_fire_dmg_mod() * addDmg * 0.5 );
							}
							
							//add_action.AddDamage( theGame.params.DAMAGE_NAME_FIRE, sp_fire_dmg_mod() * addDmg  );
							//theGame.witcherLog.AddMessage("ORIG DAMAGE  = " + totalDmg );
							//theGame.witcherLog.AddMessage("ADD DAMAGE  = " + addDmg * 0.5 );
							
							//theGame.GetGuiManager().ShowNotification( "DAMAGE = " + addDmg );
							
							effect = SpellsCreateFXEntityAtPelvisTemp( getQSSpawner().CommonSpells.swordless_hits, true, ((CActor) action.victim) );
							effect.PlayEffect( 'igni_slash_hit' );
							effect.SoundEvent("fx_fire_geralt_fire_hit");
							effect.DestroyAfter(5);
							
							if ( RandF() <= 0.1 )
							{
								((CActor) action.victim).PlayEffect('fire_hit');
								add_action.AddEffectInfo( EET_Burning, 1 );
							}
							
							((CActor) action.victim).OnIgniHit( NULL );
						}
						else
						{
							GetAssassinChain().forceDecrease();
						}
					}
					break;
				case ST_Quen:
					{
						if ( !((W3Action_Attack) action).IsParried() )
						{
							effect = theGame.CreateEntity( getQSSpawner().CommonSpells.assassin_dodge, bonePosition, rotation );
							effect.PlayEffect('assassin_slash_quen');
							effect.DestroyAfter(3);
							
							if ( monsterCategory == MC_Magicals  )
							{
								addDmg *= 1.15;
								
								effect = SpellsCreateFXEntityAtPelvisTemp( getQSSpawner().CommonSpells.explosions, true, ((CActor) action.victim) );
								effect.PlayEffect( 'old_gods_hit' );
								effect.SoundEvent("magic_man_fx_lightning");
								effect.DestroyAfter(5);
								
								//theGame.GetGuiManager().ShowNotification( "MC_Magicals" );
							}
							else
							{
								effect = SpellsCreateFXEntityAtPelvisTemp( getQSSpawner().CommonSpells.explosions, true, ((CActor) action.victim) );
								effect.PlayEffect( 'old_gods_hit_short' );
								effect.SoundEvent("magic_yennefer_cast");
								effect.DestroyAfter(5);
							}
							
							thePlayer.GatherEntitiesInAttackRange( targets, 'slash_short' );
							if ( !targets.Contains( ((CActor) action.victim) ) )
							{
								action.processedDmg.vitalityDamage *= 0.5;
								action.processedDmg.essenceDamage *= 0.5;
								add_action.AddDamage( theGame.params.DAMAGE_NAME_SHOCK, sp_shock_dmg_mod() * addDmg * 0.5 );
							}
							
							if ( RandF() <= 0.2 )
							{
								add_action.AddEffectInfo( EET_Confusion, 5 );
								((CActor) action.victim).PlayEffect('hit_electric_quen');
								
								action.ClearDamage();
								action.processedDmg.vitalityDamage = 0;
								action.processedDmg.essenceDamage = 0;
								
								add_action.ClearDamage();
								add_action.processedDmg.vitalityDamage = 0;
								add_action.processedDmg.essenceDamage = 0;
							}
						}
						else
						{
							GetAssassinChain().forceDecrease();
						}
					}
					break;
				case ST_Yrden:
					{
						//rotation.Yaw = boneRotation.Yaw;
						//rotation.Pitch = boneRotation.Pitch;
					
						thePlayer.GatherEntitiesInAttackRange( targets, 'slash_short' );
					
						effect = theGame.CreateEntity( getQSSpawner().CommonSpells.assassin_dodge, bonePosition, rotation );
						effect.PlayEffect('assassin_slash_yrden');
						effect.DestroyAfter(3);
						
						if ( monsterCategory == MC_Specter || monsterCategory == MC_Vampire || monsterCategory == MC_Cursed  )
						{
							if ( ((W3Action_Attack) action).IsParried() )
							{
								//theGame.GetGuiManager().ShowNotification( "NO DAMAGE" );
								
								add_action.AddDamage( theGame.params.DAMAGE_NAME_DIRECT, get_swords_damage_light() );
							
								add_action.AddEffectInfo( EET_Stagger );
								((CActor) action.victim).SoundEvent("cmb_play_hit_heavy");
							}
							else
							{
								if ( !targets.Contains( ((CActor) action.victim) ) )
								{
									action.processedDmg.vitalityDamage *= 0.5;
									action.processedDmg.essenceDamage *= 0.5;
								}
							
								addDmg *= 1.15;
								add_action.AddDamage( theGame.params.DAMAGE_NAME_DIRECT, sp_direct_dmg_mod() * addDmg );
							}
							
							effect = SpellsCreateFXEntityAtPelvisTemp( getQSSpawner().CommonSpells.sword_ring_small_effects, true, ((CActor) action.victim) );
							effect.PlayEffect( 'yrden_shock_cut' );
							effect.SoundEvent("sign_yrden_shock_activate");
							effect.DestroyAfter(5);
						}
						else if ( !targets.Contains( ((CActor) action.victim) ) )
						{
							action.SetWasDodged();
							action.SetHitAnimationPlayType(EAHA_ForceNo);
							action.SetCanPlayHitParticle( false );
							action.ClearEffects();
							action.ClearDamage();
							action.processedDmg.vitalityDamage = 0;
							action.processedDmg.essenceDamage = 0;
						}
						
						if ( RandF() <= 0.1 )
						{
							if(	!((CActor) action.victim).IsHuman() && !((CActor) action.victim).IsAnimal()	)
							{	
								abs.Clear();
								((CActor) action.victim).GetCharacterStats().GetAbilities(abs, false);
								dm = theGame.GetDefinitionsManager();
								for( z=abs.Size()-1; z>=0; z-=1 )
								{
									if( !dm.AbilityHasTag(abs[z], theGame.params.TAG_MONSTER_SKILL) || ((CActor) action.victim).IsAbilityBlocked(abs[z]) )
									{
										abs.EraseFast(z);
									}
								}
								if( abs.Size() > 0 ) 
								{
									for( z=abs.Size()-1; z>=0; z-=1 )
									{
										((CActor) action.victim).BlockAbility( abs[z], true, 5 );
									}
									
									effect = SpellsCreateFXEntityAtPelvisTemp( getQSSpawner().CommonSpells.mutation2_critical, true, ((CActor) action.victim) );
									effect.PlayEffect( 'critical_yrden' );
									effect.DestroyAfter(5);
								}
							}
						}
					}
					break;
				default:		
					break;
				
			}
			
			theGame.damageMgr.ProcessAction( add_action );
			
			((CActor) action.victim).ShowFloatingValue( hudModuleDamageType, action.GetDamageDealt() + add_action.GetDamageDealt(), false );
			
			delete add_action;
	
		}
		
		
		if ( thePlayer.HasBuff( EET_AssassinBless ) )
		{
			crit_chance = get_spellpower_spells( true ) * 0.1;
			if ( RandF() <= crit_chance )
			{
				action.SetCriticalHit();
			}
			//theGame.witcherLog.AddMessage("CRIT : " + crit_chance );
		}
		
		if ( thePlayer.HasBuff( EET_Invisibilityspell ) )
		{	
			action.SetCriticalHit();
			
			if ( action.DealsAnyDamage() )
			{
				thePlayer.RemoveBuff( EET_Invisibilityspell );
			}
		}
		
		if ( GetMagicVigil().spell_name == 'death_from_behind' && action.DealsAnyDamage() && action.IsActionMelee() && !action.IsDoTDamage() )
		{
			//if ( RandF() <= 0.2 )
			//{
				//((W3Action_Attack) add_action).SetApplyBuffsIfParried(true);
				action.SetProcessBuffsIfNoDamage(true);
				//action.AddEffectInfo( EET_Burning, 1 );
			//}
		
			action.SetCriticalHit();
			//theGame.witcherLog.AddMessage("DEATH FROM BEHIND "  );
		}
		
		if ( GetMagicAddCombat().active && GetMagicAddCombat().animType == ATS_ShieldAttack )
		{
			((CActor) action.victim).GetBoneWorldPositionAndRotationByIndex( ((W3Action_Attack) action).GetHitBoneIndex(), bonePosition, boneRotation );
			rotation = thePlayer.GetInventory().GetItemEntityUnsafe(thePlayer.GetInventory().GetCurrentlyHeldSword()).GetWorldRotation();
			rotation.Roll = 90;
			effect = theGame.CreateEntity( getQSSpawner().CommonSpells.assassin_dodge, bonePosition, rotation );
			effect.PlayEffect('assassin_slash_yrden');	effect.PlayEffect('assassin_slash_yrden');
			effect.DestroyAfter(3);
		}
		
		if ( GetMagicAddCombat().active && ( GetMagicAddCombat().animType == ATS_Thrust || GetMagicAddCombat().animType == ATS_Far ) )
		{
			if(	((CActor) action.victim).UsesEssence() )
			{	
				//action.processedDmg.essenceDamage += action.processedDmg.essenceDamage * dmg_incr / 100;
				action.processedDmg.essenceDamage *= 1.3;
			}
			else
			{
				//action.processedDmg.vitalityDamage += action.processedDmg.vitalityDamage * dmg_incr / 100;
				action.processedDmg.vitalityDamage *= 1.3;
			}
		}
		
		if ( action.IsActionMelee() && action.DealsAnyDamage() )
		{
			if ( SPGetVampiricFlame_1() && is_holding_sword_spells() )
			{
				totalDmg = action.GetDamageDealt();
				
				action.SetUnderwaterDisplayDamageHack();
				
				//theGame.witcherLog.AddMessage("DAMAGE 0  " + (string)totalDmg );
				//addDmg = totalDmg * get_spellpower_spells( true ) * get_imbued_swords_mult();
				//addDmg *= 1.20;
				addDmg =  totalDmg * 0.1;
				addDmg += addDmg * get_imbued_swords_mult();
				//theGame.witcherLog.AddMessage("DAMAGE  " + (string)addDmg );
				
				add_action = new W3DamageAction in theGame.damageMgr;
				add_action.Initialize(thePlayer,((CActor) action.victim),thePlayer,thePlayer.GetName(),EHRT_None,CPS_Undefined,false,false,true,false);
				add_action.SetProcessBuffsIfNoDamage(true);
				add_action.SetUnderwaterDisplayDamageHack();
				add_action.AddDamage( theGame.params.DAMAGE_NAME_FIRE, sp_fire_dmg_mod() * addDmg  );
				
				if ( spells_can_dismember( ((CActor) action.victim) ) )
				{
					add_action.SetForceExplosionDismemberment();
				}
				
				//if ( RandF() <= 0.5 )
				//{
					add_action.AddEffectInfo( EET_Bleeding, RandRangeF( 2, 0.5 ) );
					
				//}
				
				theGame.damageMgr.ProcessAction( add_action );
				
				((CActor) action.victim).ShowFloatingValue( hudModuleDamageType, action.GetDamageDealt() + add_action.GetDamageDealt(), false );
				
				delete add_action;
				
				if ( action.IsCriticalHit() )
				{
					GetWitcherPlayer().GainStat( BCS_Vitality, MinF( GetWitcherPlayer().GetMaxHealth()*0.01, action.GetDamageDealt() ) );
					//theGame.witcherLog.AddMessage("DAMAGE  " + (string)action.GetDamageDealt() );
					//theGame.witcherLog.AddMessage("DAMAGE  " + (string)MinF( GetWitcherPlayer().GetMaxHealth()*0.01, action.GetDamageDealt() ) );
					
					effect = SpellsCreateFXEntityAtPelvisTemp( getQSSpawner().CommonSpells.swordless_hits, true, ((CActor) action.victim) );
					effect.PlayEffect( 'blood_moon_sword_hit' );
					effect.DestroyAfter(5);
					
					effect = SpellsCreateFXEntityAtPelvisTemp( getQSSpawner().CommonSpells.wintersouls_effects, true, ((CActor) action.victim) );
					effect.PlayEffect( 'winter_shield_hit_actor_sound' );
					effect.StopEffect( 'winter_shield_hit_actor_sound' );
					effect.DestroyAfter(5);
				}
				
				//((CActor) action.victim).OnIgniHit( NULL );
			}
		
			if ( SPGetFlameOfDawn_1() && is_holding_sword_spells() )
			{
				totalDmg = action.GetDamageDealt();
				
				action.SetUnderwaterDisplayDamageHack();
				
				//theGame.witcherLog.AddMessage("DAMAGE 0  " + (string)totalDmg );
				//addDmg = totalDmg * get_spellpower_spells( true ) * get_imbued_swords_mult();
				//addDmg *= 1.20;
				addDmg =  totalDmg * 0.3;
				addDmg += addDmg * get_imbued_swords_mult();
				//theGame.witcherLog.AddMessage("DAMAGE  " + (string)addDmg );
				
				add_action = new W3DamageAction in theGame.damageMgr;
				add_action.Initialize(thePlayer,((CActor) action.victim),thePlayer,thePlayer.GetName(),EHRT_None,CPS_Undefined,false,false,true,false);
				add_action.SetProcessBuffsIfNoDamage(true);
				add_action.SetUnderwaterDisplayDamageHack();
				add_action.AddDamage( theGame.params.DAMAGE_NAME_FIRE, sp_fire_dmg_mod() * addDmg  );
				
				if ( spells_can_dismember( ((CActor) action.victim) ) )
				{
					add_action.SetForceExplosionDismemberment();
				}
				
				if ( RandF() <= 0.25 )
				{
					add_action.AddEffectInfo( EET_Burning, 1 );
				}
				else
				{
					{
						effect = SpellsCreateFXEntityAtPelvisTemp( getQSSpawner().CommonSpells.swordless_hits, true, ((CActor) action.victim) );
						effect.PlayEffect( 'igni_slash_hit' );
						effect.DestroyAfter(5);
					}
					
					effect = SpellsCreateFXEntityAtPelvisTemp( getQSSpawner().CommonSpells.wintersouls_effects, true, ((CActor) action.victim) );
					effect.PlayEffect( 'winter_shield_hit_actor_sound' );
					effect.StopEffect( 'winter_shield_hit_actor_sound' );
					effect.DestroyAfter(5);
				}
				
				theGame.damageMgr.ProcessAction( add_action );
				
				((CActor) action.victim).ShowFloatingValue( hudModuleDamageType, action.GetDamageDealt() + add_action.GetDamageDealt(), false );
				
				delete add_action;
				
				((CActor) action.victim).OnIgniHit( NULL );
			}
			
			if ( SPGetUlacileBlade_1() && is_holding_sword_spells() )
			{
				totalDmg = action.GetDamageDealt();
				
				action.SetUnderwaterDisplayDamageHack();
				
				//theGame.witcherLog.AddMessage("DAMAGE 0  " + (string)totalDmg );
				//addDmg = totalDmg * get_spellpower_spells( true ) * get_imbued_swords_mult();
				//addDmg *= 1.20;
				addDmg =  totalDmg * 0.3;
				addDmg += addDmg * get_imbued_swords_mult();
				//theGame.witcherLog.AddMessage("DAMAGE  " + (string)addDmg );
				
				add_action = new W3DamageAction in theGame.damageMgr;
				add_action.Initialize(thePlayer,((CActor) action.victim),thePlayer,thePlayer.GetName(),EHRT_None,CPS_Undefined,false,false,true,false);
				add_action.SetProcessBuffsIfNoDamage(true);
				add_action.SetUnderwaterDisplayDamageHack();
				
				if ( spells_can_dismember( ((CActor) action.victim) ) )
				{
					add_action.SetForceExplosionDismemberment();
				}
				
				if ( RandF() <= 0.2 )
				{
					add_action.AddEffectInfo( EET_Confusion, 4 );
					((CActor) action.victim).PlayEffect('hit_electric_quen');
					
					action.ClearDamage();
					action.processedDmg.vitalityDamage = 0;
					action.processedDmg.essenceDamage = 0;
				}
				else
				{
					add_action.AddDamage( theGame.params.DAMAGE_NAME_SHOCK, sp_shock_dmg_mod() * addDmg  );
				}
				
				effect = SpellsCreateFXEntityAtPelvisTemp( getQSSpawner().CommonSpells.explosions, true, ((CActor) action.victim) );
				effect.PlayEffect( 'old_gods_hit' );
				effect.SoundEvent("magic_yennefer_cast");
				effect.DestroyAfter(5);
				
				theGame.damageMgr.ProcessAction( add_action );
				
				((CActor) action.victim).ShowFloatingValue( hudModuleDamageType, action.GetDamageDealt() + add_action.GetDamageDealt(), false );
				
				delete add_action;
				
				if ( RandF() <= 0.1 )
				{
					if(	!((CActor) action.victim).IsHuman() && !((CActor) action.victim).IsAnimal()	)
					{	
						abs.Clear();
						((CActor) action.victim).GetCharacterStats().GetAbilities(abs, false);
						dm = theGame.GetDefinitionsManager();
						for( z=abs.Size()-1; z>=0; z-=1 )
						{
							if( !dm.AbilityHasTag(abs[z], theGame.params.TAG_MONSTER_SKILL) || ((CActor) action.victim).IsAbilityBlocked(abs[z]) )
							{
								abs.EraseFast(z);
							}
						}
						if( abs.Size() > 0 ) 
						{
							for( z=abs.Size()-1; z>=0; z-=1 )
							{
								((CActor) action.victim).BlockAbility( abs[z], true, 4 );
							}
							
							effect = SpellsCreateFXEntityAtPelvisTemp( getQSSpawner().CommonSpells.mutation2_critical, true, ((CActor) action.victim) );
							effect.PlayEffect( 'critical_quen' );
							effect.DestroyAfter(5);
						}
					}
				}
			}
			
			if ( SPGetWinterBlade_1() && is_holding_sword_spells() )
			{
				totalDmg = action.GetDamageDealt();
				
				action.SetUnderwaterDisplayDamageHack();
				
				//theGame.witcherLog.AddMessage("DAMAGE 0  " + (string)totalDmg );
				//addDmg = totalDmg * get_spellpower_spells( true ) * get_imbued_swords_mult();
				//addDmg *= 1.20;
				addDmg =  totalDmg * 0.3;
				addDmg += addDmg * get_imbued_swords_mult();
				//theGame.witcherLog.AddMessage("DAMAGE  " + (string)addDmg );
				
				add_action = new W3DamageAction in theGame.damageMgr;
				add_action.Initialize(thePlayer,((CActor) action.victim),thePlayer,thePlayer.GetName(),EHRT_None,CPS_Undefined,false,false,true,false);
				add_action.SetProcessBuffsIfNoDamage(true);
				add_action.SetUnderwaterDisplayDamageHack();
				add_action.AddDamage( theGame.params.DAMAGE_NAME_FROST, sp_frost_dmg_mod() * addDmg  );
				
				if ( spells_can_dismember( ((CActor) action.victim) ) )
				{
					add_action.SetForceExplosionDismemberment();
				}
				
				if ( RandF() <= 0.1 )
				{
					add_action.AddEffectInfo( EET_Frozen, 2 );
				}
				else
				if ( RandF() <= 0.35 )
				{
					add_action.AddEffectInfo( EET_SlowdownFrost, 4 );
				}

				effect = SpellsCreateFXEntityAtPelvisTemp( getQSSpawner().CommonSpells.wintersouls_effects, true, ((CActor) action.victim) );
				effect.PlayEffect( 'wintersouls_flame_cut' );
				effect.PlayEffect( 'winter_shield_hit_actor_sound' );
				effect.StopEffect( 'winter_shield_hit_actor_sound' );
				effect.DestroyAfter(5);
				
				theGame.damageMgr.ProcessAction( add_action );
				
				((CActor) action.victim).ShowFloatingValue( hudModuleDamageType, action.GetDamageDealt() + add_action.GetDamageDealt(), false );
				
				delete add_action;
				
				((CActor) action.victim).OnAardHit( NULL );
			}
			
			if ( SPGetPoisonBlade_1() && is_holding_sword_spells() )
			{
				totalDmg = action.GetDamageDealt();
				
				action.SetUnderwaterDisplayDamageHack();
				
				//theGame.witcherLog.AddMessage("DAMAGE 0  " + (string)totalDmg );
				//addDmg = totalDmg * get_spellpower_spells( true ) * get_imbued_swords_mult();
				//addDmg *= 1.20;
				addDmg =  totalDmg * 0.3;
				addDmg += addDmg * get_imbued_swords_mult();
				//theGame.witcherLog.AddMessage("DAMAGE  " + (string)addDmg );
				
				add_action = new W3DamageAction in theGame.damageMgr;
				add_action.Initialize(thePlayer,((CActor) action.victim),thePlayer,thePlayer.GetName(),EHRT_None,CPS_Undefined,false,false,true,false);
				add_action.SetProcessBuffsIfNoDamage(true);
				add_action.SetUnderwaterDisplayDamageHack();
				add_action.AddDamage( theGame.params.DAMAGE_NAME_POISON, sp_pois_dmg_mod() * addDmg  );
				
				/*
				if ( spells_can_dismember( ((CActor) action.victim) ) )
				{
					add_action.SetForceExplosionDismemberment();
				}
				*/
				
				if ( RandF() <= 0.35 )
				{
					add_action.AddEffectInfo( EET_Poison, 4 );
				}
				
				effect = SpellsCreateFXEntityAtPelvisTemp( getQSSpawner().CommonSpells.great_swamp_effects, false, ((CActor) action.victim) );
				{
					effect.PlayEffect( 'splash' );
				}
				effect.DestroyAfter(5);
				
				
				theGame.damageMgr.ProcessAction( add_action );
				
				((CActor) action.victim).ShowFloatingValue( hudModuleDamageType, action.GetDamageDealt() + add_action.GetDamageDealt(), false );
				
				delete add_action;
				
				((CActor) action.victim).OnAardHit( NULL );
			}
			
			if ( SPGetIceBlade_1() && is_holding_sword_spells() )
			{
				totalDmg = action.GetDamageDealt();
				
				action.SetUnderwaterDisplayDamageHack();
				
				addDmg =  totalDmg * 0.4;
				addDmg += addDmg * get_imbued_swords_mult();
				addDmg2 = totalDmg * 0.1;
				addDmg2 += addDmg2 * get_imbued_swords_mult();
				
				add_action = new W3DamageAction in theGame.damageMgr;
				add_action.Initialize(thePlayer,((CActor) action.victim),thePlayer,thePlayer.GetName(),EHRT_None,CPS_Undefined,false,false,true,false);
				add_action.SetProcessBuffsIfNoDamage(true);
				add_action.SetUnderwaterDisplayDamageHack();
				add_action.AddDamage( theGame.params.DAMAGE_NAME_DIRECT, 	sp_direct_dmg_mod() * addDmg  	);
				add_action.AddDamage( theGame.params.DAMAGE_NAME_FROST, 	sp_frost_dmg_mod() 	* addDmg2  	);
				
				if ( spells_can_dismember( ((CActor) action.victim) ) )
				{
					add_action.SetForceExplosionDismemberment();
				}
				
				theGame.damageMgr.ProcessAction( add_action );
				
				((CActor) action.victim).ShowFloatingValue( hudModuleDamageType, action.GetDamageDealt() + add_action.GetDamageDealt(), false );
				
				delete add_action;
				
				((CActor) action.victim).OnAardHit( NULL );
				
				((CActor) action.victim).GetBoneWorldPositionAndRotationByIndex( ((CActor) action.victim).GetTorsoBoneIndex(), bonePosition, boneRotation );
				
				if ( GetMagicAddCombat().active && GetMagicAddCombat().GetCurrentStateName() == 'Magic_AdditionalCombat_Blades' )
				{
					if ( GetMagicAddCombat().animType == ATS_LeftHandAttack )
					{
						rotation = GetMagicAddCombat().l_blade.GetWorldRotation();
					}
					else
					{
						rotation = GetMagicAddCombat().r_blade.GetWorldRotation();
					}
				}
				else
				{
					rotation = thePlayer.GetInventory().GetItemEntityUnsafe(thePlayer.GetInventory().GetCurrentlyHeldSword()).GetWorldRotation();
				}
				
				if ( !SPGetSpiritualBlade().specialCharge 
					&& !SPGetSpiritualBlade().doingSpecialMeleeHorizontal 
					&& !SPGetSpiritualBlade().doingSpecialMeleeVertikal 
					&& !((SpiritualBladeProjectile)action.causer)
					)
				{
					effect = theGame.CreateEntity( getQSSpawner().CommonSpells.assassin_dodge, bonePosition, rotation );
					effect.PlayEffect('assassin_slash_aard');
					effect.DestroyAfter(3);
				}
			}
			
		}
		
		
		
		
		/// process_post_damage_spell_encounters +++ 
		ProcessPostHittingEnemies_spells( action );
		/// process_post_damage_spell_encounters ---
	}
}

function ProcessPostHitByEnemies_spells( action : W3DamageAction )
{
	var effect 			: CEntity;
	var txt 			: string;
	var can_play_eff	: bool;
	
	can_play_eff = false;
}

function ProcessPostHittingEnemies_spells( action : W3DamageAction )
{
}

function ProcessPreHitModifications_spells( action : W3DamageAction )
{
}



/*
		action 				= act;
		playerAttacker 		= (CR4Player)action.attacker;
		playerVictim		= (CR4Player)action.victim;
		attackAction 		= (W3Action_Attack)action;		
		actorVictim 		= (CActor)action.victim;
		actorAttacker		= (CActor)action.attacker;
		dm 					= theGame.GetDefinitionsManager();
*/

function get_damage_value_for_stream( victim : CActor, spellpower_final : float ) : float
{
	var channelDmg 									: SAbilityAttributeValue;
	var damage_value 								: float;
		
	channelDmg = thePlayer.GetSkillAttributeValue(S_Magic_s02, 'channeling_damage', false, true);
	//channelDmg += thePlayer.GetSkillAttributeValue(S_Magic_s02, 'channeling_damage', false, false) * thePlayer.GetSkillLevel(S_Magic_s02); 			// delete for vanilla
	damage_value = channelDmg.valueAdditive + channelDmg.valueMultiplicative * victim.GetMaxHealth();
	damage_value += damage_value * spellpower_final * get_spellpower_mult();
	damage_value += damage_value * get_streams_increase();
	damage_value += damage_value * get_overall_mult();
	//damage_value *= 1.75;																															// delete for vanilla

	if(	victim.UsesEssence() )
	{	
		damage_value += damage_value * get_monsters_mult();	
	}

	if ( theGame.GetInGameConfigWrapper().GetVarValue('magic_spells', 'spells_rand_dmg') )
	{
		damage_value *= RandRangeF(1.1, 0.9);
	}

	return damage_value;
}

function get_damage_value_for_cone( victim : CActor, spellpower_final : float ) : float
{
	var damage_value 								: float;

	damage_value = thePlayer.GetLevel() * get_player_level_cones();
	damage_value += damage_value * spellpower_final * get_spellpower_mult();
	damage_value += damage_value * get_overall_mult();
	
	if(	victim.UsesEssence() )
	{	
		damage_value += damage_value * get_monsters_mult();	  
	}
	
	if ( theGame.GetInGameConfigWrapper().GetVarValue('magic_spells', 'spells_rand_dmg') )
	{
		damage_value *= RandRangeF(1.1, 0.9);
	}
	
	return damage_value;
}

function get_damage_value_for_blasts( victim : CActor, spellpower_final : float ) : float
{
	var damage_value 								: float;

	damage_value = thePlayer.GetLevel() * get_player_level_blasts();
	damage_value += damage_value * spellpower_final * get_spellpower_mult();
	damage_value += damage_value * get_overall_mult();
	
	if(	victim.UsesEssence() )
	{	
		damage_value += damage_value * get_monsters_mult();	  
	}
	
	if ( theGame.GetInGameConfigWrapper().GetVarValue('magic_spells', 'spells_rand_dmg') )
	{
		damage_value *= RandRangeF(1.1, 0.9);
	}
	
	return damage_value;
}

function get_damage_value_for_trap( victim : CActor, spellpower_final : float ) : float
{
	var damage_value 								: float;

	damage_value = thePlayer.GetLevel() * get_player_level_traps();
	damage_value += damage_value * spellpower_final * get_spellpower_mult();
	damage_value += damage_value * get_overall_mult();
	
	if(	victim.UsesEssence() )
	{	
		damage_value += damage_value * get_monsters_mult();	  
	}
	
	if ( theGame.GetInGameConfigWrapper().GetVarValue('magic_spells', 'spells_rand_dmg') )
	{
		damage_value *= RandRangeF(1.1, 0.9);
	}
	
	return damage_value;
}

function get_damage_value_for_special_trap( victim : CActor, spellpower_final : float ) : float
{
	var damage_value 								: float;

	damage_value = victim.GetMaxHealth()*0.01;
	damage_value += damage_value * spellpower_final * get_spellpower_mult();
	damage_value += damage_value * get_special_traps_mult();
	damage_value += damage_value * get_overall_mult();
	
	if ( theGame.GetInGameConfigWrapper().GetVarValue('magic_spells', 'spells_rand_dmg') )
	{
		damage_value *= RandRangeF(1.1, 0.9);
	}
	
	return damage_value;
}

function get_damage_value_for_projectile( victim : CActor, spellpower_final : float, optional include_player : bool ) : float
{
	var damage_value 								: float;

	damage_value = thePlayer.GetLevel() * get_player_level_projectiles();
	damage_value += damage_value * ( spellpower_final * get_spellpower_mult() );
	damage_value += damage_value * get_overall_mult();
	
	if(	victim.UsesEssence() )
	{	
		damage_value += damage_value * get_monsters_mult();
	}
	if ( victim == thePlayer && !include_player )
	{
		damage_value = 0;
	}
	
	if ( theGame.GetInGameConfigWrapper().GetVarValue('magic_spells', 'spells_rand_dmg') )
	{
		damage_value *= RandRangeF(1.1, 0.9);
	}

	return damage_value;
}

function get_damage_value_for_cone_far( victim : CActor, spellpower_final : float ) : float
{
	var damage_value 								: float;
	
	damage_value = thePlayer.GetLevel() * get_player_level_cones_far();
	damage_value += damage_value * spellpower_final * get_spellpower_mult();
	damage_value += damage_value * get_overall_mult();
	
	if(	victim.UsesEssence() )
	{	
		damage_value += damage_value * get_monsters_mult();	  
	}
	
	if ( theGame.GetInGameConfigWrapper().GetVarValue('magic_spells', 'spells_rand_dmg') )
	{
		damage_value *= RandRangeF(1.1, 0.9);
	}
	
	return damage_value;
}

function get_damage_value_for_meteors( victim : CActor, spellpower_final : float ) : float
{
	var damage_value 								: float;

	damage_value = thePlayer.GetLevel() * get_player_level_meteors();
	damage_value += damage_value * ( spellpower_final * get_spellpower_mult() );
	damage_value += damage_value * get_overall_mult();
	
	if(	victim.UsesEssence() )
	{	
		damage_value += damage_value * get_monsters_mult();
	}
	if ( victim == thePlayer )
	{
		//theGame.witcherLog.AddMessage("damage_value  " + (string)damage_value );
		damage_value = damage_value - ( damage_value * ( spellpower_final * get_spellpower_mult() ) );
		//theGame.witcherLog.AddMessage("damage_value player  " + (string)( damage_value - ( damage_value * ( spellpower_final * 0.5 ) ) ) );
	}
	
	if ( theGame.GetInGameConfigWrapper().GetVarValue('magic_spells', 'spells_rand_dmg') )
	{
		damage_value *= RandRangeF(1.1, 0.9);
	}

	return damage_value;
}

function get_damage_value_for_iceblast( victim : CActor, spellpower_final : float ) : float
{
	var damage_value 								: float;

	damage_value = thePlayer.GetLevel() * get_player_level_iceblast();
	damage_value += damage_value * ( spellpower_final * get_spellpower_mult() );
	damage_value += damage_value * get_overall_mult();
	
	if(	victim.UsesEssence() )
	{	
		damage_value += damage_value * get_monsters_mult();
	}
	if ( victim == thePlayer )
	{
		//theGame.witcherLog.AddMessage("damage_value  " + (string)damage_value );
		damage_value = damage_value - ( damage_value * ( spellpower_final * get_spellpower_mult() ) );
		//theGame.witcherLog.AddMessage("damage_value player  " + (string)( damage_value - ( damage_value * ( spellpower_final * 0.5 ) ) ) );
	}
	
	if ( theGame.GetInGameConfigWrapper().GetVarValue('magic_spells', 'spells_rand_dmg') )
	{
		damage_value *= RandRangeF(1.1, 0.9);
	}

	return damage_value;
}

function get_damage_value_for_quilegmet( victim : CActor, spellpower_final : float ) : float
{
	var damage_value 								: float;

	damage_value = thePlayer.GetLevel() * get_player_level_guilegmet();
	damage_value += damage_value * ( spellpower_final * get_spellpower_mult() );
	damage_value += damage_value * get_overall_mult();
	
	if(	victim.UsesEssence() )
	{	
		damage_value += damage_value * get_monsters_mult();
	}
	if ( victim == thePlayer )
	{
		//theGame.witcherLog.AddMessage("damage_value  " + (string)damage_value );
		damage_value = damage_value - ( damage_value * ( spellpower_final * get_spellpower_mult() ) );
		//theGame.witcherLog.AddMessage("damage_value player  " + (string)( damage_value - ( damage_value * ( spellpower_final * 0.5 ) ) ) );
	}
	
	if ( theGame.GetInGameConfigWrapper().GetVarValue('magic_spells', 'spells_rand_dmg') )
	{
		damage_value *= RandRangeF(1.1, 0.9);
	}

	return damage_value;
}

function get_swords_damage_heavy( spellpower_final : float, optional hud : bool ) : float
{
	var curStats					: SPlayerOffenseStats;
	var sword						: SItemUniqueId;
	var damage						: float;
	var dmg_name					: name;
	
	curStats = GetWitcherPlayer().GetOffenseStatsList();
	sword = thePlayer.GetInventory().GetCurrentlyHeldSword();
	if ( thePlayer.GetInventory().ItemHasTag( sword, theGame.params.TAG_PLAYER_SILVERSWORD ) )
	{
		damage = curStats.silverStrongDmg;
		dmg_name = theGame.params.DAMAGE_NAME_SILVER;
	}
	else
	{
		damage = curStats.steelStrongDmg;
		dmg_name = theGame.params.DAMAGE_NAME_SLASHING;
	}
	
	damage += damage * ( spellpower_final * get_spellpower_mult() );
	
	if ( theGame.GetInGameConfigWrapper().GetVarValue('magic_spells', 'spells_rand_dmg') && !hud )
	{
		damage *= RandRangeF(1.1, 0.9);
	}
	
	return damage;
}

function get_swords_damage_light() : float
{
	var curStats					: SPlayerOffenseStats;
	var sword						: SItemUniqueId;
	var damage						: float;
	var dmg_name					: name;
	
	curStats = GetWitcherPlayer().GetOffenseStatsList();
	sword = thePlayer.GetInventory().GetCurrentlyHeldSword();
	if ( thePlayer.GetInventory().ItemHasTag( sword, theGame.params.TAG_PLAYER_SILVERSWORD ) )
	{
		damage = curStats.silverFastDmg;
		dmg_name = theGame.params.DAMAGE_NAME_SILVER;
	}
	else
	{
		damage = curStats.steelFastDmg;
		dmg_name = theGame.params.DAMAGE_NAME_SLASHING;
	}
	
	if ( theGame.GetInGameConfigWrapper().GetVarValue('magic_spells', 'spells_rand_dmg') )
	{
		damage *= RandRangeF(1.1, 0.9);
	}
	
	return damage;
}

function spells_swords_dmgname() : name
{
	var sword						: SItemUniqueId;
	
	sword = thePlayer.GetInventory().GetCurrentlyHeldSword();
	if ( thePlayer.GetInventory().ItemHasTag( sword, theGame.params.TAG_PLAYER_SILVERSWORD ) )
	{
		return theGame.params.DAMAGE_NAME_SILVER;
	}
	else
	{
		return theGame.params.DAMAGE_NAME_SLASHING;
	}

}
