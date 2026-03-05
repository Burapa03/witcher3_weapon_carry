state AssassinSpells in W3MagicVigil
{
	var damage_action			 						: W3DamageAction;
	var damage_value									: float;
	var actors 											: array<CActor>;
	var i												: int;
	var main_effect, effect_entity, quileg_stream		: CEntity;
	var target											: CActor; 
	var entities 										: array<CGameplayEntity>; 
	var position 										: Vector;
	var rotation 										: EulerAngles;
	var slotMatrix 										: Matrix;
	var ents_destroy									: array< CEntity >;
	var duration										: float;
	var CustomEffect									: SCustomEffectParams;
	var castDir											: Vector;
	var targetPosition									: Vector;

	event OnEnterState( prevStateName : name )
	{
		if ( !theSound.SoundIsBankLoaded("magic_man_mage.bnk") )
		{
			theSound.SoundLoadBank( "magic_man_mage.bnk", false );
		}
		if ( !theSound.SoundIsBankLoaded("qu_nml_108.bnk") )
		{
			theSound.SoundLoadBank( "qu_nml_108.bnk", false );
		}
		if ( !theSound.SoundIsBankLoaded("qu_item_demonic_saddle.bnk") )
		{
			theSound.SoundLoadBank( "qu_item_demonic_saddle.bnk", false );
		}
		
		/*
		if ( parent.spell_name == 'assassin_tornado' )
		{
			if ( parent.actor && parent.actor.IsAlive() )
			{
				thePlayer.SetSlideTarget( parent.actor );
				parent.AddTimer('rotate_towards_target', 0.0001, true );
			}
		}
		else
		if ( parent.act_signtype == ST_Axii )
		{
			if ( parent.actor && parent.actor.IsAlive() )
			{
				thePlayer.SetSlideTarget( parent.actor );
			}
			else
			{
				thePlayer.AddCustomOrientationTarget( OT_CameraOffset, 'MagicSpells' );
			}
		}
		else*/
		if ( !theGame.GetInGameConfigWrapper().GetVarValue('magic_spells_main', 'cast_to_camera') )
		{
			if ( !GetMagicVigil().IsAlt() )
			{
				if ( parent.actor && parent.actor.IsAlive() )
				{
					thePlayer.SetSlideTarget( parent.actor );
				}
				else
				{
					thePlayer.AddCustomOrientationTarget( OT_CameraOffset, 'MagicSpells' );
				}
			}
		}
		else
		{
			thePlayer.AddCustomOrientationTarget( OT_CameraOffset, 'MagicSpells' );
		}
		
		if ( parent.alternate )
		{
			thePlayer.PushState( 'camera_hack' );     
		}
		
		cast_spells_assassin_curse();
		
		cast_spells_assassin_chain();
	}
	
	event OnCastSpellAnimation( animEventName : name, animEventType : EAnimationEventType, animInfo : SAnimationEventAnimInfo )
	{
		if ( animEventName == 'cast_begin' )
		{
		}
		if ( animEventName == 'cast_throw' )
		{
			cast_spells_assassin();
		}
		if ( animEventName == 'cast_end' )
		{
			cast_spells_assassin_tornado();
			cast_spells_assassin_curse_act();
			cast_spells_assassin_execution();
			parent.GotoState( 'Vigil_Dreaming' );
		}
	}
	
	private entry function cast_spells_assassin_chain()
	{
		var chain					: AssassinChain;
		var bowCheck				: bool;
	
		bowCheck = false;
	
		if ( parent.spell_name == 'assassin_chain' )
		{
			GetMagicVigil().set_is_in_custom_anim ( true );
		
			if ( GetArdatBow() )
			{
				bowCheck = true;
				GetArdatBow().OnArdatCancel();
			}
			
			if ( bowCheck )
			{
				while( thePlayer.GetBehaviorGraphInstanceName() != 'Gameplay' )
				{
					Sleep(0.001);
				}
				bowCheck = false;
				
				animAndEffectAssassin();
				Sleep( 0.7 / thePlayer.GetAnimationTimeMultiplier() );
			}
			else
			{
				animAndEffectAssassin();
				Sleep( 0.7 / thePlayer.GetAnimationTimeMultiplier() );
			}
		
			if ( !GetAssassinChain() )
			{
				chain = (AssassinChain)theGame.CreateEntity( getQSSpawner().AssassinSpells.assassin_chain, thePlayer.GetWorldPosition() );
				chain.AddTag('spells_assassin_chain');
				thePlayer.RemoveBuff( EET_LukatielSword );
			}
			else
			{
				GetAssassinChain().UpdateDestrTimer();
			}
			
			Spells_drain_stamina( parent.stamina_cost, parent.stamina_delay, parent.signskill );
			
			parent.GotoState( 'Vigil_Dreaming' );
		}
	}
	function animAndEffectAssassin()
	{
		thePlayer.PlayEffect('generic_spell_lh');
		thePlayer.StopEffect('generic_spell_lh');	
	
		parent.sett.blendIn = 0.5f;
		parent.sett.blendOut = 0.5f;
	
		thePlayer.GetRootAnimatedComponent().PlaySlotAnimationAsync( 'man_work_sword_sharpening_03', 'PLAYER_SLOT', parent.sett );
	}
	
	private function cast_spells_assassin()
	{
		var basePos, pos			: Vector;
		var rot 					: EulerAngles;
		var spikeEnt				: CEntity;
		var PositionLocal			: Vector;
		var PositionGlobal			: Vector;
		var polarAngle, unitAngle 	: float;
		var radius, angle		 	: float;
		
		switch( parent.spell_name )
		{
			case 'assassin_bless':
				{
					//clear_guarding_buffs_spells( false );
				
					duration = 13;
					duration += duration * ( GetMagicVigil().get_magic_spellpower() * 0.5 );
				
					CustomEffect.effectType = EET_AssassinBless;
					CustomEffect.creator = GetWitcherPlayer();
					CustomEffect.duration = duration;
					GetWitcherPlayer().AddEffectCustom( CustomEffect );
					thePlayer.SoundEvent("fx_rune_activate_axii");
					thePlayer.PlayEffect('mutation_1_quen_power');
					
					FactsAdd("should_reapply_energy_trap_spells",,1);
					
					Spells_drain_stamina( parent.stamina_cost, parent.stamina_delay, parent.signskill );
				}
				
				break;
			default:		
				break;
		}
	}
	
	
	private function cast_spells_assassin_tornado()
	{
		var tornado 	: W3AssassinTornado;
	
		if ( parent.spell_name == 'assassin_tornado' )
		{
			theGame.GetEntitiesByTag('tornado_spells',ents_destroy);
			for( i=0; i<ents_destroy.Size(); i+=1 )
			{
				ents_destroy[i].AddTimer('destroy_tornado',0.0f);
			} 	
			
			parent.templatename = "dlc\magicspellsrev\data\entities\assassin_tornado.w2ent";
		
			duration = 15;
			duration += duration * ( GetMagicVigil().get_magic_spellpower() * 0.7 );
		
			//theGame.witcherLog.AddMessage("DURATION  =  " + duration);
			
			position = thePlayer.GetWorldPosition() + thePlayer.GetWorldForward()*6;
		
			position = find_position_spells( position );
		
			tornado = (W3AssassinTornado)theGame.CreateEntity( getQSSpawner().AssassinSpells.assassin_tornado, TraceFloor( position ), thePlayer.GetWorldRotation());
			tornado.AddTimer('destroy_tornado', duration );
			tornado.AddTag('tornado_spells');
			tornado.AddTag( 'spells_from_sign' );
			
			Spells_drain_stamina( parent.stamina_cost, parent.stamina_delay, parent.signskill );
		}
	}
	
	
	private function cast_spells_assassin_curse()
	{
		if ( parent.spell_name == 'assassin_curse' )
		{
			if ( parent.actor && parent.actor.IsAlive() && spells_checkAttitude( parent.actor ) 
				&& VecDistance(thePlayer.GetWorldPosition(), parent.actor.GetWorldPosition()) <= 5 )
			{
				GetMagicEffectLeft().PlayEffect('assassin_hand_simple');
				GetMagicEffectLeft().StopEffect('assassin_hand_simple');
			}
			else
			{
				thePlayer.SetBehaviorVariable( 'bStopSign', 1.f );
				thePlayer.SetBehaviorVariable( 'axiiResisted', 1.f );
				
				parent.GotoState( 'Vigil_Dreaming' );
			}
		}
	}
	private function cast_spells_assassin_curse_act()
	{
		if ( parent.spell_name == 'assassin_curse' )
		{
			duration = MaxF( 4, MinF( 10, GetMagicVigil().get_magic_spellpower() * 6 ) );
			//theGame.witcherLog.AddMessage("DURAION  =  " + duration );
		
			damage_action = new W3DamageAction in this;
			damage_action.Initialize(thePlayer,parent.actor,this,thePlayer.GetName()+"_sign",EHRT_None,CPS_SpellPower,false, false, true, false );
			damage_action.SetProcessBuffsIfNoDamage(true);
			damage_action.AddEffectInfo( EET_SpellsSlowDownAverage, duration ); 
			damage_action.AddEffectInfo( EET_CurseOfAssassin, duration ); 
			damage_action.AddEffectInfo( EET_Stagger ); 
			
			theGame.damageMgr.ProcessAction( damage_action );
			delete damage_action;
			
			parent.actor.SoundEvent('qu_nml_108_distance_wraith');
			
			effect_entity = SpellsCreateFXEntityAtPelvisTemp( getQSSpawner().CommonSpells.assassin, true, parent.actor );
			effect_entity.DestroyAfter(2);
			
			main_effect = SpellsCreateFXEntityAtBoneTemp( getQSSpawner().CommonSpells.assassin, 'l_hand', true, thePlayer );
			main_effect.PlayEffect( 'assassin_drain', effect_entity );
			main_effect.StopAllEffects();
			main_effect.DestroyAfter(5);
			
			Spells_drain_stamina( parent.stamina_cost, parent.stamina_delay, parent.signskill );
			
		}
	}
	
	private function cast_spells_assassin_execution()
	{
		var t  					: float;
		var ex					: AssassinExecution;
	
		if ( parent.spell_name == 'assassin_execution' )
		{
			if ( parent.actor && parent.actor.IsAlive() && spells_checkAttitude( parent.actor ) )
			{
				parent.templatename = "dlc\magicspellsrev\data\entities\assassin_execution.w2ent";
				ex = (AssassinExecution)theGame.CreateEntity( getQSSpawner().AssassinSpells.assassin_execution, parent.actor.GetWorldPosition() );
				
				Spells_drain_stamina( parent.stamina_cost, parent.stamina_delay, parent.signskill );
			}
		}
	}
	
	event OnLeaveState( nextStateName : name )
	{
	}
}


class AssassinExecution extends CGameplayEntity
{
	var CustomEffect	: SCustomEffectParams;
	var damage_action 	: W3DamageAction;
	var actor 			: CActor;	
	var effect			: CEntity;
	var targetpos		: Vector;
	var rotation		: EulerAngles;
	var tempname		: string;
	var stoptime		: float;
	var sound			: bool;
	var damage			: float;
	var spellpower		: float;
	var temp 			: CR4Player;
	var multiplier		: float;

	event OnSpawned( spawnData : SEntitySpawnData )
	{
		if ( !theSound.SoundIsBankLoaded("ep2_mutations_02.bnk") )
		{
			theSound.SoundLoadBank( "ep2_mutations_02.bnk", false );
		}
		
		spellpower = get_spellpower_spells_signs();
		
		multiplier = 1;
		multiplier *= spellpower;
		multiplier = ClampF( multiplier, 1, 3);
		
		//theGame.GetGuiManager().ShowNotification( "multiplier =  " + multiplier );
		
		sound = true;
	
		tempname = "dlc\magicspellsrev\data\entities\assassin_dodge.w2ent";
		stoptime = multiplier;
		
		actor = GetMagicVigil().actor;
		CreateAttachment(actor);
		
		CustomEffect.effectType = EET_SpellsSlowDownCritical;
		CustomEffect.creator = GetWitcherPlayer();
		CustomEffect.duration = stoptime;
		actor.AddEffectCustom( CustomEffect );
		
		
		AddTimer('execute', 
		0.15
		, true );
		AddTimer('execute_stop', stoptime );
		
		execute( 0.0f );
	}
	
	timer function execute( deltaTime : float, optional id : int )
	{
		if( !actor.IsAlive() )
		{
			RemoveTimers();
			DestroyAfter(0.1);
		}
	
		targetpos = actor.GetBoneWorldPosition( spells_get_pelvis_name( actor ) );
		targetpos.Z += RandRangeF( 0.5, -0.4 );
		targetpos.Y += RandRangeF( 0.4, -0.4 );
		
		rotation = thePlayer.GetWorldRotation();
		rotation.Roll = RandRange( 360, 0 );
		
		effect = theGame.CreateEntity( getQSSpawner().CommonSpells.assassin_dodge, targetpos, rotation );
		effect.PlayEffect('assassin_execute');
		effect.DestroyAfter(3);
		if ( sound )
		{
			effect.SoundEvent("cmb_play_hit_light");
		}
		else
		{
			effect.SoundEvent("cmb_play_hit_heavy");
			effect.SoundEvent("cmb_play_hit_heavy");
		}
	}

	timer function execute_stop( deltaTime : float, optional id : int )
	{
		var disable_force_dis			: bool;
		var wound 						: name;
		var explo						: bool;
	
		disable_force_dis = false;
		explo = false;
	
		RemoveTimer('execute');
		sound = false;
		execute( 0.0f );
	
		damage_action = new W3DamageAction in this;
		damage_action.Initialize(thePlayer,actor,this,thePlayer.GetName()+"_sign",EHRT_None,CPS_SpellPower,false, false, true, false );
		damage_action.SetProcessBuffsIfNoDamage(true);
		
		//damage = get_swords_damage( spellpower );
		damage = get_damage_value_for_projectile( actor, spellpower );
		
		/*if(	actor.IsHuman() || actor.IsAnimal()	)
		{	
			multiplier += 1.5;
		}
		else
		{
			multiplier += 0.75;
		}
		*/
		
		damage_action.AddDamage( theGame.params.DAMAGE_NAME_DIRECT, sp_direct_dmg_mod() * damage );
		damage_action.AddEffectInfo( EET_Stagger );
		
		damage_action.SetHitAnimationPlayType(EAHA_ForceNo);
		//damage_action.SetHitEffect('');
		//damage_action.SetHitEffect('', true );
		//damage_action.SetHitEffect('', false, true);
		//damage_action.SetHitEffect('', true, true);
	
		if ( spells_can_dismember( actor ) )
		{
			damage_action.SetForceExplosionDismemberment();
			explo = true;
		}
		else
		{
			if ( ger_random_wound( actor, wound  ) )
			{
				temp = thePlayer;
				temp.forceDismember = true;
				temp.forceDismemberName = wound;
				temp.forceDismemberChance = 100;
				temp.forceDismemberExplosion = false;
				
				disable_force_dis = true;
			}
		}
		
		theGame.damageMgr.ProcessAction( damage_action );
		delete damage_action;
		
		if( !actor.IsAlive() && explo )
		{
			effect = SpellsCreateFXEntityAtPelvisTemp( getQSSpawner().CommonSpells.assassin, true, actor );
			effect.PlayEffect( 'assassin_execution' );
			effect.StopEffect( 'assassin_execution' );
			effect.SoundEvent("ep2_mutations_02_critical_death");
			effect.DestroyAfter(5);
		}
		
		if ( disable_force_dis ) 
		{
			temp.forceDismember = false;
			disable_force_dis = false;
		}
		
		DestroyAfter(0.1);
	}
}


function ger_random_wound( actor : CActor, out wound : name ) : bool
{
	var i					: int;
	var wounds				: array< name >;
	var dismembermentComp 	: CDismembermentComponent;
	var specialWounds		: array< name >;
	var ret					: bool;

	ret = false;

	wounds.Clear();
	specialWounds.Clear();
	dismembermentComp = (CDismembermentComponent)(actor.GetComponentByClassName( 'CDismembermentComponent' ));
	if( dismembermentComp )
	{
		dismembermentComp.GetWoundsNames( wounds );
		if(wounds.Size() > 0)
		{
			dismembermentComp.GetWoundsNames( specialWounds, WTF_Explosion );
			for ( i = 0; i < specialWounds.Size(); i += 1 )
			{
				wounds.Remove( specialWounds[i] );
			}
			
			if(wounds.Size() > 0)
			{
				
				dismembermentComp.GetWoundsNames( specialWounds, WTF_Frost );
				for ( i = 0; i < specialWounds.Size(); i += 1 )
				{
					wounds.Remove( specialWounds[i] );
				}
				
				if ( wounds.Size() > 0 )
				{
					for ( i = 0; i < wounds.Size(); i += 1 )
					{
						ret = true;
						wound = wounds[ RandRange( wounds.Size() ) ];
					}
				}
			}
		}
	}
	
	
	return ret;
}

function GetAssassinChain() : AssassinChain
{
	var chain 			 : AssassinChain;
	
	chain = (AssassinChain)theGame.GetEntityByTag( 'spells_assassin_chain' );
	return chain;
}

statemachine class AssassinChain extends CGameplayEntity
{
	var CustomEffect	: SCustomEffectParams;
	var damage_action 	: W3DamageAction;
	var actor 			: CActor;	
	var effect			: CEntity;
	var targetpos		: Vector;
	var rotation		: EulerAngles;
	var tempname		: string;
	var stoptime		: float;
	var sound			: bool;
	var damage			: float;
	var spellpower		: float;
	var temp 			: CR4Player;
	var multiplier		: float;
	var attack_end		: bool;
	var addrot			: bool;
	var links			: array< CEntity >;
	var i				: int;
	var trail_name		: name;
	var destroyTime		: float;
	var force_decrease	: bool;

	event OnSpawned( spawnData : SEntitySpawnData )
	{
		if ( !theSound.SoundIsBankLoaded("magic_eredin.bnk") )
		{
			theSound.SoundLoadBank( "magic_eredin.bnk", true );
		}
		if ( !theSound.SoundIsBankLoaded("magic_man_mage.bnk") )
		{
			theSound.SoundLoadBank( "magic_man_mage.bnk", true );
		}
		if ( !theSound.SoundIsBankLoaded("ep2_mutations_02.bnk") )
		{
			theSound.SoundLoadBank( "ep2_mutations_02.bnk", true );
		}
		if ( !theSound.SoundIsBankLoaded("magic_yennefer.bnk") )
		{
			theSound.SoundLoadBank( "magic_yennefer.bnk", true );
		}
	
		force_decrease = false;
	
		destroyTime = 120;
	
		GotoState('ChainActive');
		
		CreateAttachment( thePlayer, 'r_weapon', Vector( 0, 0, 0.35 ) );
		
		AddTimer('destroy_chain', destroyTime );
		AddTimer('check_chain', 0.1, true );
	}
	
	function set_attack_end( val : bool )
	{
		attack_end = val;
		addrot = val;
	}
	
	function play_trail()
	{
		for ( i = 0; i < links.Size(); i += 1 )
		{
			if ( i >= 5 )
			{
				if ( thePlayer.GetCombatAction() == EBAT_SpecialAttack_Light )
				{
					links[i].PlayEffectSingle( trail_name );
				}
				else
				{
					links[i].PlayEffect( trail_name );
				}
			}
		}
	}
	
	function UpdateDestrTimer()
	{
		RemoveTimer('destroy_chain');
		AddTimer('destroy_chain', destroyTime );
		//theGame.GetGuiManager().ShowNotification( "UpdateDestrTimer" );
	}
	
	timer function check_chain( deltaTime : float, optional id : int )
	{
		if ( GetArdatBow() || ( !is_holding_sword_spells() && !thePlayer.GetWeaponHolster().IsOnTheMiddleOfHolstering() ) || GetBloodForm() )
		{
			destroy_chain( 0.0 );
		}
	}
	
	timer function destroy_chain( deltaTime : float, optional id : int )
	{
		RemoveTimers();
		
		for ( i = 0; i < links.Size(); i += 1 )
		{
			links[i].DestroyAllEffects();
		}
		
		DestroyAfter( 0.2 );
	}
	
	function forceDecrease()
	{
		force_decrease = true;
		AddTimer('reset_Decrease', 0.5 / thePlayer.GetAnimationTimeMultiplier() );
	}
	timer function reset_Decrease( deltaTime : float, optional id : int )
	{
		force_decrease = false;
	}
}

state ChainActive in AssassinChain
{
	var i					: int;
	var link				: CEntity;
	var matrix				: Matrix;
	var pos,pos2			: Vector;
	var rot,rot2			: EulerAngles;
	var X,Y,Z				: float;
	var R,Ya,P				: int;
	var	step				: float;
	var change_rot			: bool;
	var rotplus				: bool;
	var num					: int;
	var eff_name			: name;

	event OnEnterState( prevStateName : name )
	{
		num = 7;
	
		for ( i = 0; i < num; i += 1 )
		{
			link = theGame.CreateEntity( getQSSpawner().AssassinSpells.assassin_chain_link, thePlayer.GetWorldPosition() );
			parent.links.PushBack(link);
		}
		
		process_assassin_chain();
		//theGame.GetGuiManager().ShowNotification( parent.links.Size() );
	}

	entry function process_assassin_chain()
	{
		var l_weaponTipPos 		: Vector;
		var l_offset			: Vector;
		var rotation			: EulerAngles;
		var text				: string;
		var finalstep			: float;
		var finalroll			: float;
		var increase			: bool;
		var increase_start		: bool;
		var weaponEntity		: CItemEntity;
		var current_sign		: ESignType;
		var effect_active		: bool;
		var effect, effect_0	: CEntity;
	
		change_rot = true;
		rotplus = true;
		effect_active = false;
		increase_start = false;
		
		while( true )
		{
			if ( current_sign != GetWitcherPlayer().GetEquippedSign() 
				|| GetMagicVigil().dodge_lock 
				|| thePlayer.HasBuff( EET_LukatielSword ) 
				|| GetMagicVigil().is_inside_energy 
				|| GetMagicVigil().is_inside_veil 
				|| GetBloodForm()
				)
			{
				effect_active = false;
				for ( i = 0; i < parent.links.Size(); i += 1 )
				{
					parent.links[i].DestroyEffectIfActive( eff_name );
				}
			}
			current_sign = GetWitcherPlayer().GetEquippedSign();
			if ( !effect_active 
				&& !GetMagicVigil().dodge_lock 
				&& !thePlayer.HasBuff( EET_LukatielSword ) 
				&& !GetMagicVigil().is_inside_energy 
				&& !GetMagicVigil().is_inside_veil 
				&& !GetBloodForm()
				)
			{
				switch( current_sign )
				{
					case ST_Igni:
						{
							thePlayer.SoundEvent("fx_rune_activate_igni");
							eff_name = 'igni';
							parent.trail_name = 'igni_trail';
						}
						break;
					case ST_Axii:
						{
							thePlayer.SoundEvent("fx_rune_activate_axii");
							eff_name = 'frozen';
							parent.trail_name = 'axii_trail';
						}
						break;
					case ST_Aard:
						{
							thePlayer.SoundEvent("fx_rune_activate_aard");
							eff_name = 'aard';
							parent.trail_name = 'aard_trail';
						}
						break;
					case ST_Quen:
						{
							thePlayer.SoundEvent("fx_rune_activate_quen");
							eff_name = 'quen';
							parent.trail_name = 'quen_trail';
						}
						break;
					case ST_Yrden:
						{
							thePlayer.SoundEvent("fx_rune_activate_yrden");
							eff_name = 'yrden';
							parent.trail_name = 'yrden_trail';
						}
						break;
					default:		
						break;
				}
				
				effect_active = true;
			}
		
		
			step = 0.5;
			
			if ( is_holding_sword_spells() && 
				(
					GetMagicVigil().spell_name == 'death_from_behind'
					||
					(
						thePlayer.IsInCombatAction() 
						&& (   thePlayer.GetCombatAction() == EBAT_LightAttack 
							|| thePlayer.GetCombatAction() == EBAT_HeavyAttack 
							|| thePlayer.GetCombatAction() == EBAT_SpecialAttack_Light  
							|| thePlayer.GetCombatAction() == EBAT_SpecialAttack_Heavy ) 
					)
				)
					
					//&& !GetMagicVigil().dodge_lock 
					&& !thePlayer.HasBuff( EET_LukatielSword ) 
					&& !GetMagicVigil().is_inside_energy 
					&& !GetMagicVigil().is_inside_veil 
					) 
			{
				increase = true;
				
				if ( thePlayer.GetCombatAction() == EBAT_SpecialAttack_Light /*|| GetMagicVigil().is_inside_energy*/ )
				{
					//step = 0.04;
				}
				else
				{
					//weaponEntity = thePlayer.GetInventory().GetItemEntityUnsafe(thePlayer.GetInventory().GetItemFromSlot('r_weapon'));
					//weaponEntity.PlayEffectSingle('heavy_trail_extended_fx');
				}
			}
			else
			{
				increase = false;
				parent.attack_end = false;
				increase_start = false;
				parent.addrot = false;
			}
			
			
			if ( increase && !parent.attack_end )
			{
				if ( finalstep < step  )
				{
					finalstep += 0.1; 
					
					if ( finalstep >= step )
					{
						increase_start = true;
					}
				}
				
				if ( finalroll > -20 )
				{
					finalroll -= 2; 
				}
				finalroll = ClampF( finalroll, -20, 0 );
			}
			else if ( parent.attack_end || !increase  )
			{
				if ( finalroll < 30 && parent.addrot && increase )
				{
					finalroll += 5; 
					if ( finalroll >=30 )
					{
						parent.addrot = false;
						//parent.attack_end = false;
					}
				}
				
				if ( finalroll > 0 && !parent.addrot )
				{
					finalroll -= 4; 
				}
				
				if ( finalstep > 0 )
				{
					finalstep -= 0.01; 
				}
				
				if ( !increase )
				{
					if ( finalroll != 0 )
					{
						if ( finalroll < 0 )
						{
							finalroll += 1; 
						}
						else
						{
							finalroll -= 1; 
						}
					}
				}
			}
			
			if ( parent.force_decrease )
			{
				if ( finalstep > 0 )
				{
					finalstep -= 0.05; 
				}
				
				if ( finalroll != 0 )
				{
					if ( finalroll < 0 )
					{
						finalroll += 2; 
					}
					else
					{
						finalroll -= 2; 
					}
				}
				
			}
			
			finalstep = ClampF( finalstep, 0, step );
			
			if ( finalstep == 0 )
			{
				finalroll = 0;
			}
			
			pos.Z = finalstep;
			rot.Roll = finalroll;
			
			for ( i = 0; i < parent.links.Size(); i += 1 )
			{
				if ( i == 0 )
				{
					parent.links[i].BreakAttachment();
					parent.links[i].CreateAttachment( parent );
				}
				else
				{
					parent.links[i].BreakAttachment();
					if ( increase && !parent.attack_end )  
					{
						rot.Roll += i*0.5;
					}
					else if ( parent.addrot )
					{
						rot.Roll -= i*0.5;
					}
					
					parent.links[i].CreateAttachment( parent.links[i-1], , pos, rot );
				}
				
				if ( effect_active )
				{
					if ( finalstep > 0 )  
					{
						parent.links[i].PlayEffectSingle( eff_name );
					}
					else
					{
						if ( i!=6 )
						{
							parent.links[i].DestroyEffectIfActive( eff_name );
						}
						else
						{
							parent.links[i].PlayEffectSingle( eff_name );
						}
					}
				}
			}
		
			Sleep( 0.001 );
		}
	}
	
	event OnLeaveState( prevStateName : name )
	{
		for ( i = 0; i < parent.links.Size(); i += 1 )
		{
			parent.links[i].Destroy();
		}
		//theGame.GetGuiManager().ShowNotification( "OnLeaveState" );
	}
}

class AssassinLink extends CGameplayEntity
{
	/*
	var i			: int;
	var entities   	: array< CGameplayEntity >;
	var victim		: CActor;
	var victims		: array< CActor >;
	
	event OnSpawned( spawnData : SEntitySpawnData )
	{
		//theGame.witcherLog.AddMessage("AssassinLink  ");
		AddTimer('watching',0.0001, true);
		AddTimer('purify',1, true);
	}
	
	timer function watching( deltaTime : float, optional id : int )
	{
		entities.Clear();
		FindGameplayEntitiesInSphere(entities, GetWorldPosition(), 0.3, 100 );
		for ( i = 0; i < entities.Size(); i += 1 )
		{
			victim = (CActor)entities[i];
			if ( victim != thePlayer && spells_checkAttitude( victim ) && !victims.Contains(victim) )
			{
				theGame.witcherLog.AddMessage("ENEMY  "  );
				victims.PushBack(victim);
			}
			
		}
	}
	timer function purify( deltaTime : float, optional id : int )
	{
		victims.Clear();
	}
	*/
}