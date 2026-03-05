class W3VacuumBlast extends CGameplayEntity
{
	var actors				: array< CActor >;
	var i 					: int;
	
	event OnSpawned( spawnData : SEntitySpawnData )
	{
		if ( !theSound.SoundIsBankLoaded("magic_yennefer.bnk") )
		{
			theSound.SoundLoadBank( "magic_yennefer.bnk", false );
		}
		if ( !theSound.SoundIsBankLoaded("monster_dracolizard.bnk") )
		{
			theSound.SoundLoadBank( "monster_dracolizard.bnk", false );
		}
		if ( !theSound.SoundIsBankLoaded("ep2_mutations_09.bnk") )
		{
			theSound.SoundLoadBank( "ep2_mutations_09.bnk", false );
		}
		
		actors.Clear();
	
		SoundEvent("magic_yennefer_q310_spell_04");
	
		PlayEffect('yrden_decr_sphere');
		PlayEffect('marker_yrden');
		DestroyAfter(10);
		AddTimer('blast', 
		1.4
		);
		
		pull();
	}
	
	function pull()
	{
		var actor               : CActor;
		
		var ticket 				: SMovementAdjustmentRequestTicket;
		var movementAdjustor	: CMovementAdjustor;
		var movingAgent			: CMovingAgentComponent;
	
		actors = GetActorsInRange( this, 20, , , true );
		for( i = 0; i < actors.Size(); i += 1 )
		{	
			actor = (CActor)actors[i];
			if ( spells_checkAttitude( actor ) )
			{
				movingAgent = actor.GetMovingAgentComponent();
				movementAdjustor = actor.GetMovingAgentComponent().GetMovementAdjustor();;
				ticket = movementAdjustor.CreateNewRequest( 'vacuum_blast');
				movementAdjustor.MaxRotationAdjustmentSpeed( ticket, 12 );
				movementAdjustor.MaxLocationAdjustmentSpeed( ticket, 12 );
				movementAdjustor.AdjustLocationVertically( ticket, true );
				movementAdjustor.Continuous( ticket );
				movementAdjustor.KeepActiveFor( ticket, 1.4 );
				movementAdjustor.BlendIn( ticket, 1.4 );
				movementAdjustor.SlideTowards( ticket, this );
				//if( VecDistance( actor.GetWorldPosition(), this.GetWorldPosition() ) <= 0.3 ){	movementAdjustor.Cancel( ticket ); 	 }
			}
		}
		
		//gravity( false );
	}

	function gravity( on : bool ) 
	{
		var npc 		: CNewNPC;
		var component 	: CMovingPhysicalAgentComponent;
		
		for( i = 0; i < actors.Size(); i += 1 )
		{	
			npc = (CNewNPC)actors[i];
		
			component = ( CMovingPhysicalAgentComponent )npc.GetMovingAgentComponent();
			if( on )
			{
				npc.EnablePhysicalMovement( false );
				component.SetAnimatedMovement( false );		
				component.SnapToNavigableSpace( true );
				component.SetGravity( true );
			}
			else
			{		
				npc.EnablePhysicalMovement( true );
				component.SetAnimatedMovement( true );
				component.SnapToNavigableSpace( false );
				component.SetGravity( false );
			}
		}
	}

	timer function blast( dt : float , id : int)
	{
		var actors_blast 	: array< CGameplayEntity >;
		var target			: CActor;
		var damage_value	: float;
		var damage_action	: W3DamageAction;
	
		//gravity( true );

		PlayEffect('blast');
		SoundEvent("monster_dracolizard_combat_fireball_hit");
			
		actors_blast.Clear();
		FindGameplayEntitiesInSphere( actors_blast, this.GetWorldPosition(), 3, 100 );
		for( i = 0; i < actors_blast.Size(); i += 1 )
		{
			if ( !actors_blast[i].HasTag('spells_custom_projs') )
			{
				actors_blast[i].OnAardHit( NULL );
			}
		
			target = (CActor)actors_blast[i];
			
			//if ( target == thePlayer ) { return; }
			if ( spells_checkAttitude( target ) )
			{
				//damage_value = get_damage_value_for_cone( target, get_spellpower_spells( false, S_Magic_3 ) );
				
				damage_action =  new W3DamageAction in this;
				damage_action.Initialize(thePlayer,target,this,thePlayer.GetName()+"_sign",EHRT_None,CPS_Undefined,false, false, true, false );
				damage_action.SetProcessBuffsIfNoDamage(true);
				damage_action.SetHitReactionType(EHRT_Heavy);
				damage_action.SetHitEffect('');
				damage_action.SetHitEffect('', true );
				damage_action.SetHitEffect('', false, true);
				damage_action.SetHitEffect('', true, true);
				damage_action.SetHitAnimationPlayType(EAHA_Default);
				
				//damage_value = get_swords_damage_heavy( get_spellpower_spells( false, S_Magic_3 ) );
				damage_value = get_damage_value_for_cone( target, get_spellpower_spells( false, S_Magic_3 ) );
				
				damage_value += damage_value * StringToFloat( theGame.GetInGameConfigWrapper().GetVarValue( 'magic_spells_ardat', 'ardat_dmg_yrden' ) );
				damage_action.AddDamage( theGame.params.DAMAGE_NAME_ELEMENTAL, sp_elem_dmg_mod() * damage_value * 0.9 );
				damage_action.AddDamage( theGame.params.DAMAGE_NAME_DIRECT, sp_direct_dmg_mod() * damage_value * 0.6 );
				
				if ( spells_can_dismember( target ) )
				{
					damage_action.SetForceExplosionDismemberment();
				}
				
				theGame.damageMgr.ProcessAction( damage_action );
				delete damage_action;
			}
		}
	}
}

class W3ArdatArrow extends W3AdvancedProjectile
{
	var x,y,z 						: float;
	var meshComponent				: CMeshComponent;
	var effect						: CEntity;
	var effect_trail				: CEntity;
	var effects					: array< CEntity >;
	var i							: int;
	var trail						: name;
	var n							: float;
	var curStats					: SPlayerOffenseStats;
	var sword						: SItemUniqueId;
	var dmg_name					: name;
	var abs 						: array<name>;
	var dm 							: CDefinitionsManagerAccessor;
	var duration					: float;
	var igni_target				: bool;
	var firemine 					: W3MFireMine;
	var canPlayMainEffect 		: bool;

	event OnSpawned( spawnData : SEntitySpawnData )
	{
		var vector_attach			: Vector;
	
		vector_attach.X = 0;
		vector_attach.Y = -0.6;
		vector_attach.Z = 0;
	
		effect_trail = (CEntity)theGame.CreateEntity( GetArdatBow().arrow_effect_t, this.GetWorldPosition() );
		effect_trail.CreateAttachment( this, , vector_attach );
		effect_trail.AddTag('ardat_arrow_trails');
	
		canPlayMainEffect = false;
	
		//PlayEffect('ardat_arrow_fx');
		if ( !theSound.SoundIsBankLoaded("magic_man_mage.bnk") )
		{
			theSound.SoundLoadBank( "magic_man_mage.bnk", false );
		}
		if ( !theSound.SoundIsBankLoaded("magic_yennefer.bnk") )
		{
			theSound.SoundLoadBank( "magic_yennefer.bnk", false );
		}
		igni_target = false;
		
		PlayEffect('appear');
		
		
		AddTimer('canPlayMainEffect', 1 / thePlayer.GetBehaviorVariable( 'AttackType' ) );
	}
	
	timer function canPlayMainEffect( dt : float , id : int)
	{
		canPlayMainEffectFunk();
	}
	
	function canPlayMainEffectFunk()
	{
		DestroyEffect( 'appear' );
		canPlayMainEffect = true;
		update_effects();
	}
	
	event OnProjectileInit()
	{
		//update_effects();
		effect_trail.PlayEffect( trail );
		
		meshComponent = (CMeshComponent)GetComponentByClassName('CMeshComponent');
	}
	
	function update_effects()
	{
		var vector_attach			: Vector;
		var euler_attach			: EulerAngles;
	
		if ( !canPlayMainEffect ) { return; }
	
		DestroyAllEffects();
		remove_add_effects( true, true );
		//effect_trail.Destroy();
		effect_trail.StopAllEffects();
		trail = '';
		
		//theGame.witcherLog.AddMessage( "update_effects  "  );
	
		if ( HasTag('ardat_yrden_arrow') )
		{
			PlayEffect('yrden_fx');
		
			vector_attach.X = -0.15;
			vector_attach.Y = 0.08;
			vector_attach.Z = 0;
			euler_attach.Roll = 0;
			euler_attach.Pitch = 0;
			euler_attach.Yaw = 0;
			
			effect = (CEntity)theGame.CreateEntity( GetArdatBow().arrow_effect_t, this.GetWorldPosition() );
			effect.CreateAttachment( this, , vector_attach, euler_attach );
			effect.PlayEffect('yrden');
			effects.PushBack( effect );
			
			trail = 'yrden_trail';
			
		}
		else
		if ( HasTag('ardat_quen_arrow') )
		{
			vector_attach.X = 0;
			vector_attach.Y = -0.3;
			vector_attach.Z = 0;
			euler_attach.Roll = 0;
			euler_attach.Pitch = 90;
			euler_attach.Yaw = 0;
			
			effect = (CEntity)theGame.CreateEntity( GetArdatBow().arrow_effect_t, this.GetWorldPosition() );
			effect.CreateAttachment( this, , vector_attach, euler_attach );
			effect.PlayEffect('quen_light');
			effects.PushBack( effect );
			
			vector_attach.X = -0.04;
			vector_attach.Y = -0.65;
			vector_attach.Z = 0;
			
			euler_attach.Roll = 0;
			euler_attach.Pitch = 0;
			euler_attach.Yaw = 90;
			
			
			for( n = -0.65; n <= 0.35; n += 0.15 )
			{	
				effect = (CEntity)theGame.CreateEntity( GetArdatBow().arrow_effect_t, this.GetWorldPosition() );
				vector_attach.Y = 1*n;
				effect.CreateAttachment( this, , vector_attach, euler_attach );
				effect.PlayEffect('quen_electricity');
				effects.PushBack( effect );
			}
			
			
			trail = 'quen_trail';
		}
		else
		if ( HasTag('ardat_igni_arrow') )
		{
			vector_attach.X = 0;
			vector_attach.Y = -0.3;
			vector_attach.Z = 0;
			euler_attach.Roll = 0;
			euler_attach.Pitch = 90;
			euler_attach.Yaw = 0;
			
			effect = (CEntity)theGame.CreateEntity( GetArdatBow().arrow_effect_t, this.GetWorldPosition() );
			effect.CreateAttachment( this, , vector_attach, euler_attach );
			effect.PlayEffect('igni');
			effects.PushBack( effect );
			
			trail = 'igni_trail';
		}
		else
		if ( HasTag('ardat_axii_arrow') )
		{
			PlayEffect('axii_fx');
			
			trail = 'axii_trail';
			
		}
		else
		if ( HasTag('ardat_aard_arrow') )
		{
			vector_attach.X = 0;
			vector_attach.Y = -0.3;
			vector_attach.Z = 0;
			euler_attach.Roll = 0;
			euler_attach.Pitch = 90;
			euler_attach.Yaw = 0;
			
			effect = (CEntity)theGame.CreateEntity( GetArdatBow().arrow_effect_t, this.GetWorldPosition() );
			effect.CreateAttachment( this, , vector_attach, euler_attach );
			effect.PlayEffect('aard');
			effects.PushBack( effect );
		
			trail = 'aard_trail';
		}
	}
	
	event OnProjectileCollision( pos, normal : Vector, collidingComponent : CComponent, hitCollisionsGroups : array< name >, actorIndex : int, shapeIndex : int )
	{
		var arrowHitPos			: Vector;
		var arrowSize			: Vector;
		var boundingBox			: Box;
		var add_effect			: CEntity;
		var vacuum				: W3VacuumBlast;
		var action 				: W3DamageAction;
		var damage				: float;
		var actorVictim			: CActor;
		var boneName			: name;
		var res 				: bool;
		var rotMat				: Matrix;
		var shield				: CEntity;
		var inv 				: CInventoryComponent;
		var text				: string;
		var	ents				: array< CGameplayEntity >;
		var actors				: array< CActor >;
		var wounds				: array< name >;
		var dismembermentComp 	: CDismembermentComponent;
		var specialWounds		: array< name >;
		var wound				: name;
		var temp 				: CR4Player;
		var noticePlayerRadius	: float;
		var alarmRadius			: float;
		var gpEntity			: CGameplayEntity;


		//noticePlayerRadius = StringToInt( theGame.GetInGameConfigWrapper().GetVarValue( 'magic_spells_ardat', 'player_noticing_max_distance' ) );
		noticePlayerRadius = 20;
		
		if ( IsStopped() )
		{
			return true;
		}
		
		if(collidingComponent)
		{
			gpEntity = ( CGameplayEntity ) collidingComponent.GetEntity();
			
			if( gpEntity )
			{
				gpEntity.OnBoltHit();
				
				//theGame.GetGuiManager().ShowNotification( gpEntity );
			}
		}
	
		if ( HasTag('ardat_yrden_arrow') )
		{
			//alarmRadius = StringToInt( theGame.GetInGameConfigWrapper().GetVarValue( 'magic_spells_ardat', 'radius_to_notice_arrow_yrden' ) );
			alarmRadius = 15;
			
			if ( FactsQuerySum("geralt_was_fucking_sneaking") <= 0 )
			{
				theGame.GetBehTreeReactionManager().CreateReactionEventCustomCenter( thePlayer, 'CombatNearbyAction', 7.f, alarmRadius, 1, 999, true, true, pos );
				theGame.GetBehTreeReactionManager().CreateReactionEventCustomCenter( thePlayer, 'Danger', 7.f, alarmRadius, 1, 999, true, true, pos );
				//theGame.GetBehTreeReactionManager().CreateReactionEventCustomCenter( thePlayer, 'CastSignAction', 7.f, alarmRadius, 1, 999, true, true, pos );
			
				if ( VecDistance( this.GetWorldPosition(), thePlayer.GetWorldPosition() ) <= alarmRadius )
				{
					theGame.GetBehTreeReactionManager().CreateReactionEventCustomCenter( thePlayer, 'CastSignAction', 7.f, alarmRadius, 1, 999, true, true, pos );
				}
			}
			
			if ( FactsQuerySum("geralt_was_fucking_sneaking") <= 0 )
			{
				actors.Clear();
				actors = GetActorsInRange( this, alarmRadius, , , true );
				for( i = 0; i < actors.Size(); i += 1 )
				{
					actorVictim = (CActor)actors[i];
					
					if( actorVictim && actorVictim != thePlayer )
					{
						if ( spells_checkAttitude( actorVictim ) )
						{
							((CNewNPC)actors[i]).NoticeActor(thePlayer );
						
							if ( VecDistance( actorVictim.GetWorldPosition(), thePlayer.GetWorldPosition() ) <= noticePlayerRadius && ((CNewNPC)actorVictim).IfCanSeePlayer() )
							{
								action = new W3DamageAction in theGame.damageMgr;
								action.Initialize(thePlayer,actorVictim,this,thePlayer.GetName(),EHRT_None,CPS_Undefined,false, false, true, false );
								action.SetUnderwaterDisplayDamageHack();
								action.AddDamage(theGame.params.DAMAGE_NAME_DIRECT, 1 );
								action.SetCanPlayHitParticle( false );
								theGame.damageMgr.ProcessAction( action );
								delete action;
							}
						}
					}
				}
			}
			else
			{
				FactsAdd("Stealth_shouldReactToArdatArrow",, 1 );
			}
		
			if ( 	hitCollisionsGroups.Contains( 'Terrain' ) 
					|| hitCollisionsGroups.Contains( 'Static' ) 
					|| hitCollisionsGroups.Contains( 'Foliage' ) 
				)
			{
				this.SoundEvent("cmb_arrow_impact_dirt");
			
				//SetHideInGame(true);
				meshComponent.SetScale( Vector( 0, 0, 0 ) );
				StopProjectile();
				StopAllEffects();
				remove_add_effects( false );
				AddTimer('destroy_proj', 0.5);
				vacuum = (W3VacuumBlast)theGame.CreateEntity( getQSSpawner().ScrollofBeauty.yrden_vacuum, pos, GetWorldRotation() );
			}
			
			if(collidingComponent)
				victim = (CGameplayEntity)collidingComponent.GetEntity();
			
			if( collidingComponent )
			{	
				if ( victim && !collidedEntities.Contains(victim) && victim != thePlayer && spells_checkAttitude( (CActor)victim ) && victim.IsAlive())
				{
					add_effect = theGame.CreateEntity( GetArdatBow().add_effs, pos  );
					add_effect.PlayEffect('yrden_hit');
					add_effect.SoundEvent( 'ep2_mutations_09_bolt_impact_armor_type' );
					add_effect.DestroyAfter(3);
					
					collidedEntities.PushBack(victim);
					
					//damage = get_damage_value_for_cone( (CActor)victim, get_spellpower_spells( false, S_Magic_3 ) );
					
					action = new W3DamageAction in theGame.damageMgr;
					action.Initialize(thePlayer,(CActor)victim,this,thePlayer.GetName(),EHRT_Heavy,CPS_Undefined,false, true, false, false );
					action.SetProcessBuffsIfNoDamage(true);
					action.SetCanPlayHitParticle( true );
				
					damage = get_swords_damage_heavy( get_spellpower_spells( false, S_Magic_3 ) );
					damage += damage * StringToFloat( theGame.GetInGameConfigWrapper().GetVarValue( 'magic_spells_ardat', 'ardat_dmg_yrden' ) );
					action.AddDamage(theGame.params.DAMAGE_NAME_ELEMENTAL, sp_elem_dmg_mod() * damage * 0.15 );
					action.AddDamage(theGame.params.DAMAGE_NAME_DIRECT, sp_direct_dmg_mod() * damage * 0.15 );
					
					if ( spells_can_dismember( (CActor)victim ) )
					{
						action.SetForceExplosionDismemberment();
					}
					
					actorVictim = (CActor)victim;
					if ( hitCollisionsGroups.Contains( 'Ragdoll' ) && actorVictim )
					{
						boneName = ((CMovingPhysicalAgentComponent)actorVictim.GetMovingAgentComponent()).GetRagdollBoneName(actorIndex);
					}
					
					if ( ((CNewNPC)victim) )
					{
						if ( boneName == 'head' || boneName == 'neck' || boneName == 'hroll' || ( boneName == 'pelvis' && ((CNewNPC)victim).IsHuman() ) )
						{
							action.SetHeadShot();		
						}
					}
					
					theGame.damageMgr.ProcessAction( action );
					delete action;
				}
			}
		}
		else
		if ( HasTag('ardat_quen_arrow') )
		{
			//alarmRadius = StringToInt( theGame.GetInGameConfigWrapper().GetVarValue( 'magic_spells_ardat', 'radius_to_notice_arrow_quen' ) );
			alarmRadius = 10;
			
			if ( FactsQuerySum("geralt_was_fucking_sneaking") <= 0 )
			{
				theGame.GetBehTreeReactionManager().CreateReactionEventCustomCenter( thePlayer, 'CombatNearbyAction', 7.f, alarmRadius, 1, 999, true, true, pos );
				theGame.GetBehTreeReactionManager().CreateReactionEventCustomCenter( thePlayer, 'Danger', 7.f, alarmRadius, 1, 999, true, true, pos );
				//theGame.GetBehTreeReactionManager().CreateReactionEventCustomCenter( thePlayer, 'CastSignAction', 7.f, alarmRadius, 1, 999, true, true, pos );
			
				if ( VecDistance( this.GetWorldPosition(), thePlayer.GetWorldPosition() ) <= alarmRadius )
				{
					theGame.GetBehTreeReactionManager().CreateReactionEventCustomCenter( thePlayer, 'CastSignAction', 7.f, alarmRadius, 1, 999, true, true, pos );
				}
			}
			
			if ( FactsQuerySum("geralt_was_fucking_sneaking") <= 0 )
			{
				actors.Clear();
				actors = GetActorsInRange( this, alarmRadius, , , true );
				for( i = 0; i < actors.Size(); i += 1 )
				{
					actorVictim = (CActor)actors[i];
					
					if( actorVictim && actorVictim != thePlayer )
					{
						if ( spells_checkAttitude( actorVictim ) )
						{
							((CNewNPC)actors[i]).NoticeActor(thePlayer );
						
							if ( VecDistance( actorVictim.GetWorldPosition(), thePlayer.GetWorldPosition() ) <= noticePlayerRadius && ((CNewNPC)actorVictim).IfCanSeePlayer() )
							{
								action = new W3DamageAction in theGame.damageMgr;
								action.Initialize(thePlayer,actorVictim,this,thePlayer.GetName(),EHRT_None,CPS_Undefined,false, false, true, false );
								action.SetUnderwaterDisplayDamageHack();
								action.AddDamage(theGame.params.DAMAGE_NAME_DIRECT, 1 );
								action.SetCanPlayHitParticle( false );
								theGame.damageMgr.ProcessAction( action );
								delete action;
							}
						}
					}
				}
			}
			else
			{
				FactsAdd("Stealth_shouldReactToArdatArrow",, 1 );
			}
			
			//duration = 10;
			duration = RandRangeF( 15, 7);
		
			if ( 	hitCollisionsGroups.Contains( 'Terrain' ) 
					|| hitCollisionsGroups.Contains( 'Static' ) 
					|| hitCollisionsGroups.Contains( 'Foliage' ) 
				)
			{
				//SetHideInGame(true);
				meshComponent.SetScale( Vector( 0, 0, 0 ) );
				StopProjectile();
				StopAllEffects();
				remove_add_effects( true );
				AddTimer('destroy_proj', 0.1);
				
				add_effect = theGame.CreateEntity( GetArdatBow().add_effs, pos  );
				add_effect.PlayEffect('quen_hit');
				add_effect.SoundEvent( "magic_man_fx_lightning");
				add_effect.DestroyAfter(3);
				
				actors.Clear();
				actors = GetActorsInRange( this, 2, , , true );
				for( i = 0; i < actors.Size(); i += 1 )
				{
					actorVictim = (CActor)actors[i];
					
					if( actorVictim && !actorVictim.IsHuman() && !actorVictim.IsAnimal() && actorVictim != thePlayer )
					{	
						block_mon_abs( actorVictim, duration );
					}
				}
			}
			
			if(collidingComponent)
				victim = (CGameplayEntity)collidingComponent.GetEntity();
			
			if( collidingComponent )
			{	
				if ( victim && !collidedEntities.Contains(victim) && victim != thePlayer && ( spells_checkAttitude( (CActor)victim ) ) && victim.IsAlive())
				{
					actorVictim = (CActor)victim;
					
					//SetHideInGame(true);
					meshComponent.SetScale( Vector( 0, 0, 0 ) );
					StopProjectile();
					StopAllEffects();
					remove_add_effects( true );
					AddTimer('destroy_proj', 0.1);
				
					add_effect = theGame.CreateEntity( GetArdatBow().add_effs, pos  );
					add_effect.PlayEffect('quen_hit');
					add_effect.SoundEvent( "magic_man_fx_lightning");
					add_effect.DestroyAfter(3);
					
					collidedEntities.PushBack(victim);
					
					//damage = get_damage_value_for_projectile( (CActor)victim, get_spellpower_spells( false, S_Magic_4 ) );
					
					action = new W3DamageAction in theGame.damageMgr;
					action.Initialize(thePlayer,(CActor)victim,this,thePlayer.GetName(),EHRT_Heavy,CPS_Undefined,false, true, false, false );
					action.SetProcessBuffsIfNoDamage(true);
					action.SetCanPlayHitParticle( true );
					
					damage = get_swords_damage_heavy( get_spellpower_spells( false, S_Magic_4 ) );
					damage += damage * StringToFloat( theGame.GetInGameConfigWrapper().GetVarValue( 'magic_spells_ardat', 'ardat_dmg_quen' ) );
					if(	actorVictim.UsesEssence() )
					{	
						action.AddDamage(theGame.params.DAMAGE_NAME_ELEMENTAL, sp_elem_dmg_mod() * damage * 0.70 );
						action.AddDamage(theGame.params.DAMAGE_NAME_SHOCK, sp_shock_dmg_mod() * damage * 0.70 );
						
						block_mon_abs( actorVictim, duration );
					}
					else
					{
						action.AddDamage(theGame.params.DAMAGE_NAME_ELEMENTAL, sp_elem_dmg_mod() * damage * 0.15 );
						action.AddDamage(theGame.params.DAMAGE_NAME_SHOCK, sp_shock_dmg_mod() * damage * 0.15 );
					}
					
					if ( spells_can_dismember( (CActor)victim ) )
					{
						action.SetForceExplosionDismemberment();
					}
					
					actorVictim = (CActor)victim;
					if ( hitCollisionsGroups.Contains( 'Ragdoll' ) && actorVictim )
					{
						boneName = ((CMovingPhysicalAgentComponent)actorVictim.GetMovingAgentComponent()).GetRagdollBoneName(actorIndex);
					}
					
					if ( ((CNewNPC)victim) )
					{
						if ( boneName == 'head' || boneName == 'neck' || boneName == 'hroll' || ( boneName == 'pelvis' && ((CNewNPC)victim).IsHuman() ) )
						{
							action.SetHeadShot();		
						}
					}
					
					theGame.damageMgr.ProcessAction( action );
					delete action;
					
					if( !((CActor)victim).IsAlive() )
					{
						add_effect = SpellsCreateFXEntityAtPelvisTemp( getQSSpawner().CommonSpells.mutation_2_explode, true, ((CActor)victim) );
						add_effect.PlayEffect( 'mutation_2_quen' );
						add_effect.DestroyAfter(5);
					}
				}
			}
		}
		else
		if ( HasTag('ardat_igni_arrow') )
		{
			//alarmRadius = StringToInt( theGame.GetInGameConfigWrapper().GetVarValue( 'magic_spells_ardat', 'radius_to_notice_arrow_igni' ) );
			alarmRadius = 10;
			
			if ( FactsQuerySum("geralt_was_fucking_sneaking") <= 0 )
			{
				theGame.GetBehTreeReactionManager().CreateReactionEventCustomCenter( thePlayer, 'CombatNearbyAction', 7.f, alarmRadius, 1, 999, true, true, pos );
				theGame.GetBehTreeReactionManager().CreateReactionEventCustomCenter( thePlayer, 'Danger', 7.f, alarmRadius, 1, 999, true, true, pos );
				//theGame.GetBehTreeReactionManager().CreateReactionEventCustomCenter( thePlayer, 'CastSignAction', 7.f, alarmRadius, 1, 999, true, true, pos );
			
				if ( VecDistance( this.GetWorldPosition(), thePlayer.GetWorldPosition() ) <= alarmRadius )
				{
					theGame.GetBehTreeReactionManager().CreateReactionEventCustomCenter( thePlayer, 'CastSignAction', 7.f, alarmRadius, 1, 999, true, true, pos );
				}
			}
			
			if ( FactsQuerySum("geralt_was_fucking_sneaking") <= 0 )
			{
				actors.Clear();
				actors = GetActorsInRange( this, alarmRadius, , , true );
				for( i = 0; i < actors.Size(); i += 1 )
				{
					actorVictim = (CActor)actors[i];
					
					if( actorVictim && actorVictim != thePlayer )
					{
						if ( spells_checkAttitude( actorVictim ) )
						{
							((CNewNPC)actors[i]).NoticeActor(thePlayer );
						
							if ( VecDistance( actorVictim.GetWorldPosition(), thePlayer.GetWorldPosition() ) <= noticePlayerRadius && ((CNewNPC)actorVictim).IfCanSeePlayer() )
							{
								action = new W3DamageAction in theGame.damageMgr;
								action.Initialize(thePlayer,actorVictim,this,thePlayer.GetName(),EHRT_None,CPS_Undefined,false, false, true, false );
								action.SetUnderwaterDisplayDamageHack();
								action.AddDamage(theGame.params.DAMAGE_NAME_DIRECT, 1 );
								action.SetCanPlayHitParticle( false );
								theGame.damageMgr.ProcessAction( action );
								delete action;
							}
						}
					}
				}
			}
			else
			{
				FactsAdd("Stealth_shouldReactToArdatArrow",, 1 );
			}
		
			if ( hitCollisionsGroups.Contains( 'Static' ) || hitCollisionsGroups.Contains( 'Foliage' ) || hitCollisionsGroups.Contains( 'Terrain' ) )
			{
				//SetHideInGame(true);
				meshComponent.SetScale( Vector( 0, 0, 0 ) );
				StopProjectile();
				StopAllEffects();
				remove_add_effects( false );
				AddTimer('destroy_proj', 0.5);
				
				add_effect = theGame.CreateEntity( GetArdatBow().add_effs, pos  );
				add_effect.PlayEffect('igni_hit');
				add_effect.SoundEvent('sign_igni_charge_begin');
				add_effect.StopAllEffectsAfter(1);
				add_effect.DestroyAfter(3);
				
				ents.Clear();
				FindGameplayEntitiesInSphere(ents, pos, 1, 100 );
				for( i = 0; i < ents.Size(); i += 1 )
				{
					if( ents[i] != thePlayer )
					{	
						ents[i].OnIgniHit( NULL );
					}
					if ( (W3MFireMine)ents[i] )
					{
						igni_target = true;
					}
				}
				
				if ( !igni_target )
				{
					firemine = (W3MFireMine)theGame.CreateEntity( getQSSpawner().ScrollofBeauty.fire_mine, pos );
					firemine.StopAllEffectsAfter(15);
					firemine.DestroyAfter(17);
				}
			}
			
			if(collidingComponent)
				victim = (CGameplayEntity)collidingComponent.GetEntity();
			
			if( collidingComponent )
			{	
				victim.OnIgniHit( NULL );
				
				add_effect = theGame.CreateEntity( GetArdatBow().add_effs, pos  );
				add_effect.PlayEffect('igni_hit');
				add_effect.SoundEvent('sign_igni_charge_begin');
				add_effect.StopAllEffectsAfter(1);
				add_effect.DestroyAfter(3);
				
				if ( victim && !collidedEntities.Contains(victim) && victim != thePlayer && spells_checkAttitude( (CActor)victim ) && victim.IsAlive())
				{
					igni_target = true;
				
					collidedEntities.PushBack(victim);
					
					//damage = get_damage_value_for_projectile( (CActor)victim, get_spellpower_spells( false, S_Magic_2 ) );
					
					action = new W3DamageAction in theGame.damageMgr;
					action.Initialize(thePlayer,(CActor)victim,this,thePlayer.GetName(),EHRT_Heavy,CPS_Undefined,false, true, false, false );
					action.SetProcessBuffsIfNoDamage(true);
					action.SetCanPlayHitParticle( true );
				
					damage = get_swords_damage_heavy( get_spellpower_spells( false, S_Magic_2 ) );
					damage += damage * StringToFloat( theGame.GetInGameConfigWrapper().GetVarValue( 'magic_spells_ardat', 'ardat_dmg_igni' ) );
					action.AddDamage(theGame.params.DAMAGE_NAME_FIRE, sp_fire_dmg_mod() * damage );
					action.AddDamage(theGame.params.DAMAGE_NAME_PIERCING, damage *0.5 );
					
					if ( RandF() <=0.25 )
					{
						action.AddEffectInfo( EET_Burning, RandRangeF( 3, 0.5) );
						
						add_effect = SpellsCreateFXEntityAtPelvisTemp( getQSSpawner().CommonSpells.fire_gnosis_effects, true, ((CActor)victim) );
						add_effect.PlayEffect( 'flame' );
						add_effect.DestroyAfter(5);
					}
					
					if ( spells_can_dismember( (CActor)victim ) )
					{
						action.SetForceExplosionDismemberment();
					}
					
					actorVictim = (CActor)victim;
					if ( hitCollisionsGroups.Contains( 'Ragdoll' ) && actorVictim )
					{
						boneName = ((CMovingPhysicalAgentComponent)actorVictim.GetMovingAgentComponent()).GetRagdollBoneName(actorIndex);
					}
					
					if ( ((CNewNPC)victim) )
					{
						if ( boneName == 'head' || boneName == 'neck' || boneName == 'hroll' || ( boneName == 'pelvis' && ((CNewNPC)victim).IsHuman() ) )
						{
							action.SetHeadShot();		
						}
					}
					
					theGame.damageMgr.ProcessAction( action );
					delete action;
					
					if( !((CActor)victim).IsAlive() )
					{
						add_effect = SpellsCreateFXEntityAtPelvisTemp( getQSSpawner().CommonSpells.mutation_2_explode, true, ((CActor)victim) );
						add_effect.PlayEffect( 'mutation_2_igni' );
						add_effect.DestroyAfter(5);
					}
				}
			}
		}
		else
		if ( HasTag('ardat_axii_arrow') )
		{
			//alarmRadius = StringToInt( theGame.GetInGameConfigWrapper().GetVarValue( 'magic_spells_ardat', 'radius_to_notice_arrow_axii' ) );
			alarmRadius = 7;
			
			if ( FactsQuerySum("geralt_was_fucking_sneaking") <= 0 )
			{
				theGame.GetBehTreeReactionManager().CreateReactionEventCustomCenter( thePlayer, 'CombatNearbyAction', 7.f, alarmRadius, 1, 999, true, true, pos );
				theGame.GetBehTreeReactionManager().CreateReactionEventCustomCenter( thePlayer, 'Danger', 7.f, alarmRadius, 1, 999, true, true, pos );
				//theGame.GetBehTreeReactionManager().CreateReactionEventCustomCenter( thePlayer, 'CastSignAction', 7.f, alarmRadius, 1, 999, true, true, pos );
			
				if ( VecDistance( this.GetWorldPosition(), thePlayer.GetWorldPosition() ) <= alarmRadius )
				{
					theGame.GetBehTreeReactionManager().CreateReactionEventCustomCenter( thePlayer, 'CastSignAction', 7.f, alarmRadius, 1, 999, true, true, pos );
				}
			}
			
			if ( FactsQuerySum("geralt_was_fucking_sneaking") <= 0 )
			{
				actors.Clear();
				actors = GetActorsInRange( this, alarmRadius, , , true );
				for( i = 0; i < actors.Size(); i += 1 )
				{
					actorVictim = (CActor)actors[i];
					
					if( actorVictim && actorVictim != thePlayer )
					{
						if ( spells_checkAttitude( actorVictim ) )
						{
							((CNewNPC)actors[i]).NoticeActor(thePlayer );
						
							if ( VecDistance( actorVictim.GetWorldPosition(), thePlayer.GetWorldPosition() ) <= noticePlayerRadius && ((CNewNPC)actorVictim).IfCanSeePlayer() )
							{
								action = new W3DamageAction in theGame.damageMgr;
								action.Initialize(thePlayer,actorVictim,this,thePlayer.GetName(),EHRT_None,CPS_Undefined,false, false, true, false );
								action.SetUnderwaterDisplayDamageHack();
								action.AddDamage(theGame.params.DAMAGE_NAME_DIRECT, 1 );
								action.SetCanPlayHitParticle( false );
								theGame.damageMgr.ProcessAction( action );
								delete action;
							}
						}
					}
				}
			}
			else
			{
				FactsAdd("Stealth_shouldReactToArdatArrow",, 1 );
			}
		
			if ( 	hitCollisionsGroups.Contains( 'Terrain' ) 
					|| hitCollisionsGroups.Contains( 'Static' ) 
					|| hitCollisionsGroups.Contains( 'Foliage' ) 
					|| hitCollisionsGroups.Contains( 'Destructible' ) 
					|| hitCollisionsGroups.Contains( 'RigidBody' ) 
					|| hitCollisionsGroups.Contains( 'Corpse' ) 
					|| hitCollisionsGroups.Contains( 'Door' ) 
					|| hitCollisionsGroups.Contains( 'Dynamic' ) 
				)
			{
				this.SoundEvent("cmb_arrow_impact_dirt");
			
				StopProjectile();
				//StopAllEffects();
				remove_add_effects();
				AddTimer('destroy_proj', 5);
				
				arrowHitPos = pos;
				if( meshComponent )
				{
					boundingBox = meshComponent.GetBoundingBox();
					arrowSize = boundingBox.Max - boundingBox.Min;
					arrowHitPos += RotForward(  this.GetWorldRotation() ) * arrowSize.X * 0.3f; 
				}
				Teleport( arrowHitPos );
			}
			
			if(collidingComponent)
				victim = (CGameplayEntity)collidingComponent.GetEntity();
			
			if( collidingComponent )
			{	
				if ( victim && !collidedEntities.Contains(victim) && victim != thePlayer 
				&& victim.IsAlive())
				{
					StopProjectile();
					//StopAllEffects();
					remove_add_effects();
					AddTimer('destroy_proj', 9);
				
					actorVictim = (CActor)victim;
				
					
					collidedEntities.PushBack(victim);
					
					if ( (CNewNPC)actorVictim && ((CNewNPC)actorVictim).IsShielded(caster) ) 
					{
						((CNewNPC)actorVictim).SignalGameplayEvent('PerformAdditiveParry');
						
						this.SoundEvent("cmb_arrow_impact_wood");
						
						/*
						inv = actorVictim.GetInventory();
						shield = inv.GetItemEntityUnsafe(inv.GetItemFromSlot('l_weapon'));
						
						arrowHitPos = Vector( 0, 0, 0);
						arrowHitPos.X = RandRangeF( 0.3, 0.f );
						arrowHitPos.Z = RandRangeF( 0.3, 0.f );
						this.CreateAttachment( shield, , arrowHitPos , this.GetWorldRotation() );
						
						//this.CreateAttachmentAtBoneWS(shield, 'Root', pos, this.GetWorldRotation());
						*/
						
						this.bounceOfVelocityPreserve = 0.4;
						this.BounceOff( VecRand2D(), this.GetWorldPosition() );
						this.Init(actorVictim);
					}
					else
					{
						this.SoundEvent( "cmb_arrow_impact_body" );
					
						//theGame.witcherLog.AddMessage( "damage  = " + damage );
						
						action = new W3DamageAction in theGame.damageMgr;
						action.Initialize(thePlayer,(CActor)victim,this,thePlayer.GetName(),EHRT_Heavy,CPS_Undefined,false, true, false, false );
						action.SetProcessBuffsIfNoDamage(true);
						action.SetCanPlayHitParticle( true );
						/*
						if ( !actorVictim.HasBuff( EET_Knockdown ) && !actorVictim.HasBuff( EET_HeavyKnockdown ) 
							&& !actorVictim.GetIsRecoveringFromKnockdown() && !actorVictim.HasBuff( EET_Ragdoll ) )
						{
							action.hitReactionAnimRequested = true;
						}
						*/
						
						damage = get_swords_damage_heavy( get_spellpower_spells( false, S_Magic_5 ) );
						damage += damage * StringToFloat( theGame.GetInGameConfigWrapper().GetVarValue( 'magic_spells_ardat', 'ardat_dmg_axii' ) );
						
						if(	actorVictim.UsesEssence() )
						{	
							action.AddDamage(theGame.params.DAMAGE_NAME_SILVER, damage );
						}
						else
						{
							action.AddDamage(theGame.params.DAMAGE_NAME_SLASHING, damage*0.5 );
							action.AddDamage(theGame.params.DAMAGE_NAME_PIERCING, damage*0.5 );
						}
						//action.AddDamage(theGame.params.DAMAGE_NAME_DIRECT, damage );
						//action.AddDamage(dmg_name, damage * 0.7 );
						
						
						if ( spells_can_dismember( (CActor)victim ) )
						{
							//action.SetForceExplosionDismemberment();
						}
						/*
						if ( !((CActor)victim).HasBuff( EET_Stagger ) && RandF() <= 0.5 )
						{
							action.AddEffectInfo( EET_Stagger );
						}
						*/
						if ( hitCollisionsGroups.Contains( 'Ragdoll' ) && actorVictim )
						{
							boneName = ((CMovingPhysicalAgentComponent)actorVictim.GetMovingAgentComponent()).GetRagdollBoneName(actorIndex);
							
							//theGame.GetGuiManager().ShowNotification( boneName );
						}
						
						if ( ((CNewNPC)victim) )
						{
							if ( boneName == 'head' || boneName == 'neck' || boneName == 'hroll' || ( boneName == 'pelvis' && ((CNewNPC)victim).IsHuman() ) )
							{
								action.SetHeadShot();		
							}
						}
						
						theGame.damageMgr.ProcessAction( action );
						delete action;
										
						if( IsNameValid(boneName) )
						{
							if ( check_for_disarming_spells( boneName, ((CNewNPC) actorVictim) ) )
							{
									actorVictim.DropItemFromSlot( 'r_weapon', true );
							}
						
							if( meshComponent )
							{
								arrowHitPos = pos;
								boundingBox = meshComponent.GetBoundingBox();
								arrowSize = boundingBox.Max - boundingBox.Min;
								
								rotMat = MatrixBuiltRotation( this.GetWorldRotation() );
								rotMat = MatrixGetInverted( rotMat );
								arrowSize = VecTransformDir( rotMat, arrowSize );
								
								//if( arrowSize.Y > 0 )	
								//	arrowHitPos += RotForward(  this.GetWorldRotation() ) * arrowSize.Y * 0.1f; 
								//else	
								//	arrowHitPos -= RotForward(  this.GetWorldRotation() ) * arrowSize.Y * 0.9f; 
									
								//arrowHitPos -= RotForward(  this.GetWorldRotation() ) * arrowSize.X * 1.5f; 

								//arrowHitPos += RotForward(  this.GetWorldRotation() ) * arrowSize.X * 0.5f; 
								//arrowHitPos += RotForward(  this.GetWorldRotation() ) * arrowSize.X * 0.3f;
								arrowHitPos += GetWorldForward()*0.4;
								
							}
							
							if ( boneName )
							{
								res = this.CreateAttachmentAtBoneWS(actorVictim, boneName, arrowHitPos, this.GetWorldRotation());
								//theGame.witcherLog.AddMessage( boneName );
							}
							else
							{
								res = this.CreateAttachmentAtBoneWS(actorVictim, 'torso3', arrowHitPos, this.GetWorldRotation());
								//theGame.witcherLog.AddMessage( "torso3" );
							}
							
							if ( !res )
							{
								effect_trail.Destroy();
								remove_add_effects();
								arrowHitPos = this.GetWorldPosition();
								arrowHitPos.Z -= 50;
								this.Teleport(arrowHitPos);
								RemoveTimer('destroy_proj');
								AddTimer('destroy_proj', 1);
							}
							
						}
						else
						{
							effect_trail.Destroy();
							remove_add_effects();
							arrowHitPos = this.GetWorldPosition();
							arrowHitPos.Z -= 50;
							this.Teleport(arrowHitPos);
							RemoveTimer('destroy_proj');
							AddTimer('destroy_proj', 1);
						}
					}
				}
			}
		}
		else
		if ( HasTag('ardat_aard_arrow') )
		{
			//duration = 10;
			duration = RandRangeF( 7, 2);
		
			//alarmRadius = StringToInt( theGame.GetInGameConfigWrapper().GetVarValue( 'magic_spells_ardat', 'radius_to_notice_arrow_aard' ) );
			alarmRadius = 7;
			
			if ( FactsQuerySum("geralt_was_fucking_sneaking") <= 0 )
			{
				theGame.GetBehTreeReactionManager().CreateReactionEventCustomCenter( thePlayer, 'CombatNearbyAction', 7.f, alarmRadius, 1, 999, true, true, pos );
				theGame.GetBehTreeReactionManager().CreateReactionEventCustomCenter( thePlayer, 'Danger', 7.f, alarmRadius, 1, 999, true, true, pos );
				//theGame.GetBehTreeReactionManager().CreateReactionEventCustomCenter( thePlayer, 'CastSignAction', 7.f, alarmRadius, 1, 999, true, true, pos );
			
				if ( VecDistance( this.GetWorldPosition(), thePlayer.GetWorldPosition() ) <= alarmRadius )
				{
					theGame.GetBehTreeReactionManager().CreateReactionEventCustomCenter( thePlayer, 'CastSignAction', 7.f, alarmRadius, 1, 999, true, true, pos );
				}
			}
			
			actors.Clear();
			actors = GetActorsInRange( this, alarmRadius, , , true );
			for( i = 0; i < actors.Size(); i += 1 )
			{
				actorVictim = (CActor)actors[i];
				
				if( actorVictim && actorVictim != thePlayer )
				{
					if ( spells_checkAttitude( actorVictim ) )
					{
						((CNewNPC)actors[i]).NoticeActor(thePlayer );
					
						if ( VecDistance( actorVictim.GetWorldPosition(), thePlayer.GetWorldPosition() ) <= noticePlayerRadius && ((CNewNPC)actorVictim).IfCanSeePlayer() )
						{
							action = new W3DamageAction in theGame.damageMgr;
							action.Initialize(thePlayer,actorVictim,this,thePlayer.GetName(),EHRT_None,CPS_Undefined,false, false, true, false );
							action.SetUnderwaterDisplayDamageHack();
							action.AddDamage(theGame.params.DAMAGE_NAME_DIRECT, 1 );
							action.SetCanPlayHitParticle( false );
							theGame.damageMgr.ProcessAction( action );
							delete action;
						}
					}
				}
			}
		
			if ( 	hitCollisionsGroups.Contains( 'Terrain' ) 
					|| hitCollisionsGroups.Contains( 'Static' ) 
					|| hitCollisionsGroups.Contains( 'Foliage' ) 
				)
			{
				isActive = false;
				//SetHideInGame(true);
				meshComponent.SetScale( Vector( 0, 0, 0 ) );
				//StopProjectile();
				StopAllEffects();
				AddTimer('destroy_proj', 1);
				remove_add_effects( false );
				
				this.SoundEvent("cmb_arrow_impact_dirt");
			}
			
			if(collidingComponent)
				victim = (CGameplayEntity)collidingComponent.GetEntity();
			
			if( collidingComponent && isActive )
			{	
				
				if ( victim && !collidedEntities.Contains(victim) && victim != thePlayer 
					&& victim.IsAlive())
				{
					actorVictim = (CActor)victim;
				
					add_effect = theGame.CreateEntity( GetArdatBow().add_effs, pos  );
					add_effect.PlayEffect('aard_hit');
					add_effect.SoundEvent( 'ep2_mutations_09_bolt_impact_armor_type' );
					add_effect.DestroyAfter(3);
				
					collidedEntities.PushBack(victim);
					
					action = new W3DamageAction in theGame.damageMgr;
					action.Initialize(thePlayer,(CActor)victim,this,thePlayer.GetName(),EHRT_Heavy,CPS_Undefined,false, true, false, false );
					action.SetProcessBuffsIfNoDamage(true);
					action.SetCanPlayHitParticle( true );
				
					damage = get_swords_damage_heavy( get_spellpower_spells( false, S_Magic_1 ) );
					damage += damage * StringToFloat( theGame.GetInGameConfigWrapper().GetVarValue( 'magic_spells_ardat', 'ardat_dmg_aard' ) );
					if(	actorVictim.UsesEssence() )
					{	
						action.AddDamage(theGame.params.DAMAGE_NAME_SILVER, damage );
					}
					else
					{
						action.AddDamage(theGame.params.DAMAGE_NAME_SLASHING, damage*0.5 );
						action.AddDamage(theGame.params.DAMAGE_NAME_PIERCING, damage*0.5 );
					}
					//action.AddDamage(theGame.params.DAMAGE_NAME_DIRECT, sp_direct_dmg_mod() * damage * 1.5 );
					
					if( RandF() <= 0.75 )
					{
						action.AddEffectInfo( EET_Bleeding, duration );
					}
					
					/*
					if ( !((CActor)victim).HasBuff( EET_Stagger ) && RandF() <= 0.5 )
					{
						action.AddEffectInfo( EET_Stagger );
					}
					*/
					
					if ( spells_can_dismember( (CActor)victim ) )
					{
						//action.SetForceExplosionDismemberment();
					}
					
					actorVictim = (CActor)victim;
					if ( hitCollisionsGroups.Contains( 'Ragdoll' ) && actorVictim )
					{
						boneName = ((CMovingPhysicalAgentComponent)actorVictim.GetMovingAgentComponent()).GetRagdollBoneName(actorIndex);
					}
					
					if ( ((CNewNPC)victim) )
					{
						if ( boneName == 'head' || boneName == 'neck' || boneName == 'hroll' || ( boneName == 'pelvis' && ((CNewNPC)victim).IsHuman() ) )
						{
							action.SetHeadShot();		
						}
					}
					
					/*
					//((CActor)action.victim)
					wounds.Clear();
					specialWounds.Clear();
					dismembermentComp = (CDismembermentComponent)(((CActor)action.victim).GetComponentByClassName( 'CDismembermentComponent' ));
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
										text += "<br/>";
										text += (string)wounds[i];
									}
								}
								
							}
						}
						
						wound = ((CActor)action.victim).GetNearestWoundForBone( actorIndex, pos, WTF_Cut );
						temp = thePlayer;
						temp.forceDismember = true;
						temp.forceDismemberName = wound;
						temp.forceDismemberChance = 100;
						temp.forceDismemberExplosion = false;
						
						
						theGame.GetGuiManager().ShowNotification( wound );
						
					}
					*/
					
					theGame.damageMgr.ProcessAction( action );
					delete action;
					
				}
			}
		}
		
		/*
		//theGame.witcherLog.AddMessage( "OnProjectileCollision" );
		if ( hitCollisionsGroups.Contains( 'Terrain' ) || hitCollisionsGroups.Contains( 'Static' ) )
		{
			StopProjectile();
			StopAllEffects();
			remove_add_effects();
			AddTimer('destroy_proj', 5);
			
			this.SoundEvent("cmb_arrow_impact_dirt");
			
			arrowHitPos = pos;
			if( meshComponent )
			{
				boundingBox = meshComponent.GetBoundingBox();
				arrowSize = boundingBox.Max - boundingBox.Min;
				arrowHitPos += RotForward(  this.GetWorldRotation() ) * arrowSize.X * 0.3f; 
			}
			Teleport( arrowHitPos );
		}
		*/
	}
	
	function block_mon_abs( actorVictim : CActor, duration : float )
	{
		var z 	: int;
	
		abs.Clear();
		actorVictim.GetCharacterStats().GetAbilities(abs, false);
		dm = theGame.GetDefinitionsManager();
		for( z=abs.Size()-1; z>=0; z-=1 )
		{
			if( !dm.AbilityHasTag(abs[z], theGame.params.TAG_MONSTER_SKILL) || actorVictim.IsAbilityBlocked(abs[z]) )
			{
				abs.EraseFast(z);
			}
		}
		if( abs.Size() > 0 ) 
		{
			for( z=abs.Size()-1; z>=0; z-=1 )
			{
				actorVictim.BlockAbility( abs[z], true, duration );
			}
		}
	}
	
	timer function destroy_proj( dt : float , id : int)
	{
		DestroyAllEffects();
		Destroy();
	}
	
	function remove_add_effects( optional instant : bool, optional skipTrail : bool )
	{
		for( i=0; i<effects.Size(); i+=1 )
		{
			if ( instant )
			{
				effects[i].DestroyAllEffects();
				//effect_trail.DestroyAllEffects();
			}
			else
			{
				effects[i].StopAllEffects();
				//effect_trail.StopAllEffects();
			}
			effects[i].DestroyAfter(5);
		}
		if ( !skipTrail )
		{
			effect_trail.StopAllEffects();
			effect_trail.DestroyAfter(5);
		}
		
		//theGame.witcherLog.AddMessage( "remove_add_effects" );
	}
	
	event OnDestroyed()
	{
		remove_add_effects();
	}
	
	function DestroyCustom()
	{
		BreakAttachment();
		RemoveTimers();
		RemoveTag('ardat_arrow_ready');
		DestroyAllEffects();
		remove_add_effects( true );
		PlayEffect('disappear');
		DestroyAfter(0.7);
		
		AddTimer('destr_tel', 0.5 );
	}
	
	timer function destr_tel( dt : float , id : int)
	{
		Teleport( GetWorldPosition() + Vector( 0, 0, -10 ) );
	}
}


function GetArdatBow() : ArdatBowSpells
{
	var Ardat 			 : ArdatBowSpells;
	
	Ardat = (ArdatBowSpells)theGame.GetEntityByTag( 'spells_ardat_bow_entity' );
	return Ardat;
}

statemachine class ArdatBowSpells extends CEntity
{
	var ardat_bow_active				: bool;
	var timer_name						: name;
	var ardat_aiming					: bool;
	var ardat_cancel					: bool;
	var beh_attached					: bool;
	var to_aiming						: bool;
	var is_dodging						: bool;
	var dodge_lock						: bool;
	var animsett						: SAnimatedComponentSlotAnimationSettings;
	var lock_input						: bool;
	var euler							: EulerAngles;
	var weaponEntity 					: CEntity;
	var shoot_reload					: bool;
	var destr_eff_played				: bool;
	var input_pressed					: bool;
	var camera_timestamp, rotYaw		: float;
	var angledist 						: float;
	var lastanimmult					: float;
	var animid							: int;
	var animidplayer					: array<int>;
	var input_timestamp				: float;
	var asettmove						: SAnimatedComponentSlotAnimationSettings;
	var actual_aiming					: bool;
	var speeded_up						: bool;
	var i 								: int;
	var can_move						: bool;
	var cant_interrupt				: bool;
	var dodge_type						: name;
	var attach_changed				: bool;
	var ext_anim_speed				: int;
	var ardat_arrow					: W3ArdatArrow;
	var anim_aim_id					: array<int>;
	var int_time_mod					: float;
	var string_effect					: CEntity;
	var dummy							: CEntity;
	var middle_effect					: CEntity;
	var cam_fov_spells				: float;
	var canApplySlowmo				: bool;
	var fly_speed						: float;
	var stamina_cost					: float;
	var last_req_stamina				: float;
	var stamina_delay					: float;
	var focus_action_key				: name;
	var should_shoot					: bool;
	var saveLockId						: int;
	var is_aiming_enhance				: bool;
	var current_sign					: ESignType;
	
	var sound_t 						: CEntityTemplate;
	var effect_t 						: CEntityTemplate;
	var add_effs		                : CEntityTemplate;
	var arrow_t 		                : CEntityTemplate;
	var arrow_effect_t				: CEntityTemplate;
	var effectRad_t					: CEntityTemplate;
	var effectRad						: CEntity;

	
	var exitArdat						: bool;
	
	event OnIdleStart(){}
	
	event OnWalkStart(){}
	event OnWalkEnd(){}
	
	event OnAimStart(){}
	event OnAimEnd(){}
	event OnAimLoopStart(){}
	event OnAimLoopEnd(){}
	event OnShootStart(){}
	event OnShootEnd(){}
	event OnShootEndStart(){}
	event OnShootEndEnd(){}
	event OnReloadStart(){}
	event OnReloadEnd(){}
	
	event OnSetBehSpeed( speed : float ){}
	event OnSetBehSpeedInternal( anim : name, optional fromFocus : bool ){}
	
	event OnArdatCancel(){}
	event OnArdatCancelForce(){}
	
	
	function set_is_aiming_enhance( val : bool )
	{
		is_aiming_enhance = val;
	}
	
	event OnSpawned( spawnData : SEntitySpawnData )
	{
		var vector_attach 	: Vector;
		
		if ( !theSound.SoundIsBankLoaded("magic_geralt.bnk") )
		{
			theSound.SoundLoadBank( "magic_geralt.bnk", false );
		}
	
		focus_action_key = 'CastSign';
	
		animid = -1;
	
		SetHideInGame( true );
	
		
		weaponEntity = thePlayer.GetInventory().GetItemEntityUnsafe(thePlayer.GetInventory().GetItemFromSlot('r_weapon'));
		
		//thePlayer.BlockAction( EIAB_DrawWeapon, 'MagicSpellsArdat_Sword' );
		//thePlayer.BlockAction( EIAB_Interactions, 'MagicSpellsArdat_Sword' );
		//thePlayer.BlockAction( EIAB_FastTravel, 'MagicSpellsArdat_Sword' );
		//thePlayer.BlockAction( EIAB_FastTravelGlobal, 'MagicSpellsArdat_Sword' );
		//thePlayer.BlockAction( EIAB_MountVehicle, 'MagicSpellsArdat_Sword' );
		//thePlayer.BlockAction( EIAB_OpenMeditation, 'MagicSpellsArdat_Sword' );
		//thePlayer.BlockAction( EIAB_MeditationWaiting, 'MagicSpellsArdat_Sword' );
		thePlayer.BlockAction( EIAB_SwordAttack, 'MagicSpellsArdat_Sword' );
		thePlayer.BlockAction( EIAB_LightAttacks, 'MagicSpellsArdat_Sword' );
		thePlayer.BlockAction( EIAB_HeavyAttacks, 'MagicSpellsArdat_Sword' );
		thePlayer.BlockAction( EIAB_SpecialAttackLight, 'MagicSpellsArdat_Sword' );
		thePlayer.BlockAction( EIAB_SpecialAttackHeavy, 'MagicSpellsArdat_Sword' );
		//thePlayer.BlockAction( EIAB_CallHorse, 'MagicSpellsArdat_Sword' );
		//thePlayer.BlockAction( EIAB_Crossbow, 'MagicSpellsArdat_Sword' );
		//thePlayer.BlockAction( EIAB_HardLock, 'MagicSpellsArdat_Sword' );
		
		Register_Ardat_Keys_MainState();
	
		beh_attached 			= false;
		ardat_aiming 			= false;
		ardat_cancel 			= false;
		to_aiming 				= false;
		is_dodging 			= false;
		dodge_lock 			= false;
		destr_eff_played 		= false;
		speeded_up 			= false;
		input_pressed 			= false;
		can_move 				= true;
		cant_interrupt 		= false;
		actual_aiming 			= false;
		
		int_time_mod = 0;
		cam_fov_spells = 0;
	
		CreateAttachment(thePlayer, 'l_weapon');
		
		AddTimer('checking_ardat', 0.0001, true );
		
		GotoState('Ardat_Bow_State');
	}
	
	
	function set_ardat_evade_end()
	{
		cant_interrupt = false;
		thePlayer.SetBIsCombatActionAllowed( true );
		AddTimer('disable_lock', 0.2f );
	}
	
	function set_arrow_tags( optional without_sound : bool, optional aiming : bool )
	{
		var axii_arrow : bool;
	
		ardat_arrow.RemoveTag( 'ardat_yrden_arrow');
		ardat_arrow.RemoveTag( 'ardat_quen_arrow' );
		ardat_arrow.RemoveTag( 'ardat_igni_arrow' );
		ardat_arrow.RemoveTag( 'ardat_axii_arrow' );
		ardat_arrow.RemoveTag( 'ardat_aard_arrow' );
		stamina_cost = 1000;
		stamina_delay = 0.4;
		last_req_stamina = 1000;
		axii_arrow = true;
		
		if ( aiming )
		{
			switch( GetWitcherPlayer().GetEquippedSign() )
			{
				case ST_Yrden:
				{
					stamina_cost = StringToFloat( theGame.GetInGameConfigWrapper().GetVarValue( 'magic_spells_ardat', 'ardat_stamina_yrden' ) );
					if ( thePlayer.GetStat(BCS_Stamina) >= stamina_cost )
					{
						ardat_arrow.AddTag( 'ardat_yrden_arrow' );
						fly_speed = 30;
						axii_arrow = false;
						
						if ( !without_sound )
						{
							thePlayer.SoundEvent("fx_rune_activate_yrden");
						}
					}
				}
				break;
				case ST_Quen:
				{
					stamina_cost = StringToFloat( theGame.GetInGameConfigWrapper().GetVarValue( 'magic_spells_ardat', 'ardat_stamina_quen' ) );
					if ( thePlayer.GetStat(BCS_Stamina) >= stamina_cost )
					{
						ardat_arrow.AddTag( 'ardat_quen_arrow' );
						fly_speed = 40;
						axii_arrow = false;
						
						if ( !without_sound )
						{
							thePlayer.SoundEvent("fx_rune_activate_quen");
						}
					}
				}
				break;
				case ST_Igni:
				{
					stamina_cost = StringToFloat( theGame.GetInGameConfigWrapper().GetVarValue( 'magic_spells_ardat', 'ardat_stamina_igni' ) );
					if ( thePlayer.GetStat(BCS_Stamina) >= stamina_cost )
					{
						ardat_arrow.AddTag( 'ardat_igni_arrow' );
						fly_speed = 40;
						axii_arrow = false;
						
						if ( !without_sound )
						{
							thePlayer.SoundEvent("fx_rune_activate_igni");
						}
					}
				}
				break;
				case ST_Aard:
				{
					stamina_cost = StringToFloat( theGame.GetInGameConfigWrapper().GetVarValue( 'magic_spells_ardat', 'ardat_stamina_aard' ) );
					if ( thePlayer.GetStat(BCS_Stamina) >= stamina_cost )
					{
						ardat_arrow.AddTag( 'ardat_aard_arrow' );
						fly_speed = 50;
						axii_arrow = false;
						
						if ( !without_sound )
						{
							thePlayer.SoundEvent("fx_rune_activate_aard");
						}
					}
				}
				break;
				default:		
				break;
			}
		}
		
		if ( axii_arrow )
		{
			last_req_stamina = stamina_cost;
			
			ardat_arrow.AddTag( 'ardat_axii_arrow' );
			fly_speed = 60;
			stamina_cost = StringToFloat( theGame.GetInGameConfigWrapper().GetVarValue( 'magic_spells_ardat', 'ardat_stamina_axii' ) );;
			stamina_delay = 0;
			
			if ( !without_sound )
			{
				thePlayer.SoundEvent("fx_rune_activate_axii");
			}
		}
		
		ardat_arrow.update_effects();
	}
	
	function play_string_effect( play : bool )
	{
		if ( play ) 
		{
			string_effect.PlayEffect('guard', dummy );
			dummy.PlayEffect('guard_end');
		}
		else
		{
			string_effect.DestroyAllEffects();
			dummy.DestroyAllEffects();
		}
	}
	function play_string_effect_guard( time_val : float )
	{
		RemoveTimer('reapply_string_effect');
		play_string_effect( false );
		string_effect.PlayEffect('guard_hit', dummy );
		dummy.PlayEffect('guard_end_hit');
		AddTimer('reapply_string_effect', time_val / thePlayer.GetAnimationTimeMultiplier() );
	}
	timer function reapply_string_effect( deltaTime : float, optional id : int)
	{
		string_effect.DestroyAllEffects();
		dummy.DestroyAllEffects();
		if ( thePlayer.IsGuarded() )
		{
			play_string_effect( true );
		}
	}
	
	timer function manage_buff_prot_timer( deltaTime : float, optional id : int)
	{
		manage_buff_prot( true );
	}
	function manage_buff_prot( value : bool )
	{
		if ( value )
		{
			thePlayer.SetCanPlayHitAnim( false );
			thePlayer.AddBuffImmunity	( EET_Stagger,					'ardat_bow_spells', false);
			thePlayer.AddBuffImmunity	( EET_LongStagger,				'ardat_bow_spells', false);
			thePlayer.AddBuffImmunity	( EET_Knockdown,				'ardat_bow_spells', false);
			thePlayer.AddBuffImmunity	( EET_HeavyKnockdown,			'ardat_bow_spells', false);
			thePlayer.AddBuffImmunity	( EET_KnockdownTypeApplicator,	'ardat_bow_spells', false);
		}
		else
		{
			RemoveTimer('manage_buff_prot_timer');
			thePlayer.SetCanPlayHitAnim( true );
			thePlayer.RemoveBuffImmunity( EET_Stagger,					'ardat_bow_spells');
			thePlayer.RemoveBuffImmunity( EET_LongStagger,				'ardat_bow_spells');
			thePlayer.RemoveBuffImmunity( EET_Knockdown,				'ardat_bow_spells');
			thePlayer.RemoveBuffImmunity( EET_HeavyKnockdown,			'ardat_bow_spells');
			thePlayer.RemoveBuffImmunity( EET_KnockdownTypeApplicator,	'ardat_bow_spells');
		}
	}
	
	
	function slow_mo_aim( value : bool )
	{
		OnSlowMo_aim( value );
	}
	event OnSlowMo_aim( value : bool ){}
	
	
	timer function remove_aim_slowmo( deltaTime : float, optional id : int)
	{
		thePlayer.playerAiming.RemoveAimingSloMo();
		canApplySlowmo = true;
	}
	
	function set_ext_anim_speed( value : int )
	{
		ext_anim_speed = value;
	}
	
	function manage_ardat_arrow( create : bool, optional deattach : bool )
	{
		var vector_attach 	: Vector;
		var euler_attach 	: EulerAngles;
		var arrow 			: W3ArdatArrow;
		
		vector_attach.X = 0;
		vector_attach.Y = 0;
		vector_attach.Z = 0.02;
		
		euler_attach.Roll += 0;
		euler_attach.Pitch += 1;
		euler_attach.Yaw += 0;
		
		
		if ( create && !theGame.GetEntityByTag('ardat_arrow_ready') )
		{
			ardat_arrow = (W3ArdatArrow)theGame.CreateEntity( arrow_t, GetWorldPosition());
			ardat_arrow.CreateAttachment( thePlayer, 'r_weapon_arrow' , vector_attach, euler_attach );
			ardat_arrow.AddTag( 'spells_custom_projs' );
			ardat_arrow.AddTag( 'spells_from_sign' );
			ardat_arrow.AddTag( 'ardat_arrow_ready' );
			
			set_arrow_tags( true, ardat_aiming );
		}
		else if ( !create && !ardat_arrow.HasTag('ardat_arrow_fly_away') )
		{
			if ( !deattach )
			{
				ardat_arrow.Teleport( GetWorldPosition() + Vector( 0, 0, -100 ) );
				ardat_arrow.RemoveTag('ardat_arrow_ready');
				ardat_arrow.DestroyAllEffects();
				ardat_arrow.remove_add_effects( true );
				ardat_arrow.DestroyAfter(0.1);
			}
			else
			{
				ardat_arrow.DestroyCustom();
			}
		}
	}
	
	function Register_Ardat_Keys_MainState()
	{
		theInput.RegisterListener( this,							'OnArdatLightAttack',  				'AttackLight' );
		theInput.RegisterListener( this,							'OnArdatHeavyAttack', 				'AttackHeavy' );
																													
		theInput.RegisterListener( this,							'OnArdatLightAttack2',  			'AttackWithAlternateLight' );
		theInput.RegisterListener( this,							'OnArdatHeavyAttack2', 				'AttackWithAlternateHeavy' );
	}	
	function UnRegister_Ardat_Keys_MainState()	
	{	
		//theGame.witcherLog.AddMessage( "UnRegister_Ardat_Keys_MainState" );
	
		if ( !GetMagicAddCombat().active )
		{
			theInput.RegisterListener( thePlayer.GetInputHandler(), 	'OnCbtAttackLight', 				'AttackLight' );
			theInput.RegisterListener( thePlayer.GetInputHandler(), 	'OnCbtAttackHeavy', 				'AttackHeavy' );
																											
			theInput.RegisterListener( thePlayer.GetInputHandler(), 	'OnCbtAttackWithAlternateLight', 	'AttackWithAlternateLight' );
			theInput.RegisterListener( thePlayer.GetInputHandler(), 	'OnCbtAttackWithAlternateHeavy', 	'AttackWithAlternateHeavy' );
		}
		else
		{
			GetMagicAddCombat().MCombatRegisterListeners();
		}
	}	
		
	function Register_Ardat_Keys_Aim()	
	{	
		theInput.RegisterListener( this,							'OnArdatDodge', 					'Dodge' );
		theInput.RegisterListener( this,							'OnArdatRoll',  					'CbtRoll' );
		theInput.RegisterListener( this,							'OnArdatGuard', 					'LockAndGuard' );
	}			
	function UnRegister_Ardat_Keys_Aim()			
	{			
		theInput.RegisterListener( thePlayer.GetInputHandler(), 	'OnCbtDodge', 						'Dodge' );
		theInput.RegisterListener( thePlayer.GetInputHandler(), 	'OnCbtRoll', 						'CbtRoll' );
		theInput.RegisterListener( thePlayer.GetInputHandler(), 	'OnCbtLockAndGuard', 				'LockAndGuard' );
	}
	
	event OnArdatLightAttack_roll()	{}
	event OnArdatHeavyAttack_roll()	{}
	
	function ardat_bow_spell_init_beh( val : bool )
	{
		if ( val )
		{
			if ( !beh_attached )
			{
				thePlayer.AttachBehaviorSync('SpellsBowBehavior');
				beh_attached = true;
			}
		}
		else
		{
			if ( beh_attached )
			{
				thePlayer.DetachBehavior('SpellsBowBehavior');
				beh_attached = false;
			}
		}
	}

	timer function rotate_towards_camera_ardat( deltaTime : float , id : int)
	{
		var movementAdjustor 														: CMovementAdjustor;
		var ticket_spell	 														: SMovementAdjustmentRequestTicket;	
		
		if ( input_pressed ) { return; }
		
		movementAdjustor = thePlayer.GetMovingAgentComponent().GetMovementAdjustor();
		ticket_spell = movementAdjustor.CreateNewRequest( 'Spells_rotation');
		movementAdjustor.MaxRotationAdjustmentSpeed( ticket_spell, 750 );
		movementAdjustor.MaxLocationAdjustmentSpeed( ticket_spell, 750 );
		movementAdjustor.RotateTo( ticket_spell, VecHeading( theCamera.GetCameraDirection() ) );
	}
	
	var actor 		: CActor;
	var camDir		: Vector;
	function rotate_towards_target_ardat( enable : bool )
	{
		var movementAdjustor 														: CMovementAdjustor;
		var ticket_spell	 														: SMovementAdjustmentRequestTicket;	
		
		movementAdjustor = thePlayer.GetMovingAgentComponent().GetMovementAdjustor();
		
		if ( !enable )
		{
			movementAdjustor.CancelByName( 'Spells_rotation_quickshooting');
			return;
		}
		
		movementAdjustor.CancelAll();
		ticket_spell = movementAdjustor.CreateNewRequest( 'Spells_rotation_quickshooting');
		movementAdjustor.MaxRotationAdjustmentSpeed( ticket_spell, 1080 );
		movementAdjustor.AdjustmentDuration(ticket_spell, 0.2 / thePlayer.GetAnimationTimeMultiplier() );
		movementAdjustor.NotifyScript( ticket_spell, this, 'OnMARotationEnd', MAN_RotationAdjustmentReachedDestination );
		if ( actor )
		{
			movementAdjustor.RotateTowards( ticket_spell, actor );
		}
		else
		{
			movementAdjustor.RotateTo( ticket_spell, VecHeading( camDir ) );
		}
	}

	
	event OnActivateBowBehSpells(){}
	event OnDeactivateBowBehSpells(){}
	event OnDeactivateBowSpells(){}
	
	timer function checking_ardat( deltaTime : float , id : int)
	{
		if ( thePlayer.IsInCombat() && thePlayer.GetBehaviorGraphInstanceName() == 'Gameplay' && !thePlayer.IsHoldingItemInLHand() && ardat_bow_active )
		{
			OnActivateBowBehSpells();
		}
		/*
		else if ( ( !thePlayer.IsInCombat() || thePlayer.IsHoldingItemInLHand() ) 
				&& !thePlayer.IsPerformingFinisher() && thePlayer.GetBehaviorGraphInstanceName() == 'SpellsBehaviorArdat' )
		{
			OnDeactivateBowBehSpells();
		}
		*/
		
		if ( ardat_aiming )
		{
			if ( GetArdatBow().ardat_arrow && !GetArdatBow().ardat_arrow.HasTag('ardat_arrow_fly_away') )
			{
				if ( current_sign != GetWitcherPlayer().GetEquippedSign() )
				{
					GetArdatBow().set_arrow_tags( , ardat_aiming );
				}
				current_sign = GetWitcherPlayer().GetEquippedSign();
				
				if ( thePlayer.GetStat(BCS_Stamina) >= GetArdatBow().last_req_stamina )
				{
					GetArdatBow().set_arrow_tags( , ardat_aiming );
				}
			}
		}
		
		if ( thePlayer.IsGuarded() && !theInput.IsActionPressed('Guard') && !theInput.IsActionPressed('LockAndGuard') )
		{
			thePlayer.SetGuarded(false);
			thePlayer.OnGuardedReleased();	
		}
	
		if ( ardat_bow_active && !exitArdat )
		{
			if ( thePlayer.IsGuarded() || GetMagicVigil().GetCurrentStateName() != 'Vigil_Dreaming' || GetMagicVigil().is_in_manual_aiming 
				|| GetWitcherPlayer().IsCastingSign() || thePlayer.IsCurrentlyDodging() || GetMagicVigil().performingDodge || thePlayer.GetIsSprinting() || thePlayer.GetIsRunning() 
				//|| thePlayer.GetBehaviorVariable( 'combatActionType' ) == (int)CAT_ItemThrow
				//|| thePlayer.GetCombatAction() == EBAT_ItemUse
				|| thePlayer.IsThrowingItem() || thePlayer.IsCrossbowHeld() || thePlayer.GetCurrentStateName() == 'CAAnimation'
				)
			{
				if ( !attach_changed )
				{
					attach_changed = true;
					
					BreakAttachment();
					if ( !thePlayer.IsCurrentlyDodging() && !thePlayer.GetIsSprinting() && !thePlayer.GetIsRunning() )
					{
						euler = EulerAngles( 0, 0, 0 );	euler.Yaw += 180;
					}
					else
					{
						euler = EulerAngles( 0, 0, 0 );	euler.Yaw += 45;
					}
					CreateAttachment( thePlayer, 'r_weapon', , euler );
					
					
					if ( thePlayer.IsGuarded() )
					{
						play_string_effect( true );
						
						AddTimer('manage_buff_prot_timer', 0.1, true );
						manage_buff_prot( true );
					}
					
					manage_ardat_arrow( false, true );
					
					GetRootAnimatedComponent().SetAnimationSpeedMultiplier( 10 );
					GetRootAnimatedComponent().PlaySkeletalAnimationAsync( 'man_npc_bow_effect_immobile_start_right', false );
				}
			}
			else if ( !thePlayer.IsInCombatAction() )
			{
				if ( attach_changed )
				{
					attach_changed = false;
					BreakAttachment();
					euler = EulerAngles( 0, 0, 0 );		euler.Yaw += 45;
					
					if ( thePlayer.GetBehaviorGraphInstanceName() == 'Gameplay' && !to_aiming )
					{
						CreateAttachment(thePlayer, 'r_weapon', , euler );
					}
					else
					{
						if ( !to_aiming )
						{
							GetRootAnimatedComponent().SetAnimationSpeedMultiplier( 1 );
							GetRootAnimatedComponent().PlaySkeletalAnimationAsync( 'man_npc_bow_idle_lp_01', true );
						}
						CreateAttachment(thePlayer, 'l_weapon');
					}
					
					play_string_effect( false );
					
					manage_buff_prot( false );
					
					if ( thePlayer.IsInCombat() )
					{
						manage_ardat_arrow( true );
					}
				}
			}
		}
	
	
		if ( ardat_bow_active )
		{
			
			/*
			if ( thePlayer.IsInCombat() )
			{
				FactsSet( "ardat_was_in_combat", 1, 1 );
			}
			
			if ( FactsQuerySum( "ardat_was_in_combat" ) >0 && !thePlayer.IsInCombat() )
			{
				if ( ardat_aiming )
				{
					cant_interrupt = true;
					OnDeinit_ardat_aiming();
				}
			}
			*/
		}

		/*
		if ( theInput.GetActionValue('GI_AxisLeftY') != 0 || theInput.GetActionValue('GI_AxisLeftX') != 0 )
		{
			OnInputPressed();
		}
		
		if ( theInput.GetActionValue('GI_AxisLeftY') == 0 && theInput.GetActionValue('GI_AxisLeftX') == 0 )
		{
			OnInputReleased();
		}
		*/
		/*
		if ( theInput.IsActionJustPressed( 'Sprint' ) )
		{
			OnAimingPressed();
		}
		*/
		if ( thePlayer.IsSwimming()
			|| theGame.IsDialogOrCutscenePlaying() 
			|| thePlayer.IsInNonGameplayCutscene()
			//|| thePlayer.IsInGameplayScene()
			|| theGame.IsCurrentlyPlayingNonGameplayScene()
			
			|| !is_holding_sword_spells( true )
			|| thePlayer.GetWeaponHolster().IsOnTheMiddleOfHolstering()
			
			|| thePlayer.IsHoldingItemInLHand()
			//|| 	thePlayer.GetCurrentStateName() == 'PlayerDialogScene'
			
			|| 	thePlayer.IsUsingBoat()
			|| 	thePlayer.IsUsingHorse()
			|| 	thePlayer.IsUsingVehicle()
			||	thePlayer.GetCurrentStateName()== 'Meditation' 
			|| 	thePlayer.GetCurrentStateName()== 'MeditationWaiting' 
			|| 	thePlayer.GetCurrentStateName()== 'W3EEMeditation' 
			||	thePlayer.GetCurrentStateName()== 'AlchemyBrewing'
			) 
		{	
			//cant_interrupt = true;
			BreakAttachment();
			RemoveTimer('checking_ardat');
			OnArdatCancelForce();
		}
	}
	
	event OnInputPressed(){}
	event OnInputReleased(){}
	
	event OnAimingPressed(){}

	timer function disable_lock( deltaTime : float , id : int)
	{
		lock_input = false;
	}
	
	event OnDeinit_ardat_aiming( optional smooth : bool ){}

	function DestroyArdat( optional effect : bool )
	{	
		OnDeinit_ardat_aiming();
		
		manage_buff_prot( false );
	
		string_effect.DestroyAllEffects();
		string_effect.Destroy();
		
		dummy.Destroy();
		
		middle_effect.Destroy();
		
		//effectRad.Destroy();
	
		if ( !destr_eff_played )
		{
			//Destroy_effect();
		}
	
		RemoveTag( 'spells_ardat_bow_entity' );
		weaponEntity.SetHideInGame( false );
		
		if ( !effect )
		{
			DestroyAllEffects();
			SetHideInGame( true );
		}
		DestroyAfter(3);
		ardat_bow_active = false;
		UnRegister_Ardat_Keys_MainState();
		thePlayer.BlockAllActions( 'MagicSpellsArdat', false );
		//thePlayer.UnblockAction( EIAB_DrawWeapon, 'MagicSpellsArdat_Sword' );
		//thePlayer.UnblockAction( EIAB_Interactions, 'MagicSpellsArdat_Sword' );
		//thePlayer.UnblockAction( EIAB_FastTravel, 'MagicSpellsArdat_Sword' );
		//thePlayer.UnblockAction( EIAB_FastTravelGlobal, 'MagicSpellsArdat_Sword' );
		//thePlayer.UnblockAction( EIAB_MountVehicle, 'MagicSpellsArdat_Sword' );
		//thePlayer.UnblockAction( EIAB_OpenMeditation, 'MagicSpellsArdat_Sword' );
		//thePlayer.UnblockAction( EIAB_MeditationWaiting, 'MagicSpellsArdat_Sword' );
		thePlayer.UnblockAction( EIAB_SwordAttack, 'MagicSpellsArdat_Sword' );
		thePlayer.UnblockAction( EIAB_LightAttacks, 'MagicSpellsArdat_Sword' );
		thePlayer.UnblockAction( EIAB_HeavyAttacks, 'MagicSpellsArdat_Sword' );
		thePlayer.UnblockAction( EIAB_SpecialAttackLight, 'MagicSpellsArdat_Sword' );
		thePlayer.UnblockAction( EIAB_SpecialAttackHeavy, 'MagicSpellsArdat_Sword' );
		//thePlayer.UnblockAction( EIAB_CallHorse, 'MagicSpellsArdat_Sword' );
		//thePlayer.UnblockAction( EIAB_Crossbow, 'MagicSpellsArdat_Sword' );
		thePlayer.UnblockAction( EIAB_HardLock, 'MagicSpellsArdat_Sword' );
		
		manage_ardat_arrow( false );
	}
	
	
	event OnDestroyed()
	{
		FactsRemove( "spellsArdatBowAiming" );
		theGame.ReleaseNoSaveLock( saveLockId );
	}
}

state Ardat_Bow_State_Empty in ArdatBowSpells
{
	event OnEnterState( prevStateName : name )
	{
		ardat_wait();
	}
	
	entry function ardat_wait()
	{
		Sleep( 0.5 );
		parent.GotoState('Ardat_Bow_State');
	}
	
	event OnLeaveState( nextStateName : name )
	{
	}
}

state Ardat_Bow_State in ArdatBowSpells
{
	var animsett						: SAnimatedComponentSlotAnimationSettings;
	var actionBlockingExceptions 	: array<EInputActionBlock>;
	var behSpeed						: float;
	var bowSpeed						: float;
	var additionalSpeed				: float;
	var lastSpeed						: float;

	event OnEnterState( prevStateName : name )
	{
		actionBlockingExceptions.PushBack( EIAB_Movement 				);
		actionBlockingExceptions.PushBack( EIAB_RunAndSprint 			);
		actionBlockingExceptions.PushBack( EIAB_Climb 					);
		actionBlockingExceptions.PushBack( EIAB_Slide 					);
		actionBlockingExceptions.PushBack( EIAB_Sprint					);
		actionBlockingExceptions.PushBack( EIAB_HardLock 				);
		actionBlockingExceptions.PushBack( EIAB_CameraLock			);
		actionBlockingExceptions.PushBack( EIAB_Interactions, 			);
		actionBlockingExceptions.PushBack( EIAB_InteractionAction, 		);
		
		additionalSpeed = 0;
	
		parent.exitArdat				= false;
		parent.lock_input 			= false;
		parent.can_move 				= false;
	
		if ( !parent.ardat_bow_active )
		{
			Ardat_Start();
		}
	}
	
	
	event OnActivateBowBehSpells()
	{
		if ( !aiming && parent.ardat_bow_active )
		{
			act_bow_beh_combat();
		}
	}
	entry function act_bow_beh_combat()
	{
		var stupidArray 	: array< name >;
		var idlePose		: name;
		
		parent.LockEntryFunction(true);
		
		thePlayer.GotoState('Combat');
		thePlayer.SetPlayerCombatStance( PCS_AlertNear, true );
		
		stupidArray.Clear();
		stupidArray.PushBack( 'SpellsBehaviorArdat' );
		thePlayer.ActivateAndSyncBehaviors( stupidArray );
		
		if ( thePlayer.GetCombatIdleStance() == 0.f ) { idlePose = 'man_npc_bow_idle_rp_01'; } else { idlePose = 'man_npc_bow_idle_lp_01'; }

		animsett.blendIn = 0.2;
		animsett.blendOut = 1;
		thePlayer.GetRootAnimatedComponent().PlaySlotAnimationAsync( idlePose, 'PLAYER_SLOT', animsett );
		
		animsett.blendIn = 0.2;
		thePlayer.GetRootAnimatedComponent().PlaySlotAnimationAsync( idlePose, 'PLAYER_SLOT', animsett );

		Sleep( 0.05 / thePlayer.GetAnimationTimeMultiplier() );

		thePlayer.GetRootAnimatedComponent().PlaySlotAnimationAsync( '', 'PLAYER_SLOT', animsett );
		
		if ( thePlayer.IsInCombat() )
		{	
			parent.BreakAttachment();
			parent.CreateAttachment(thePlayer, 'l_weapon');
			bowAnimation( 'man_npc_bow_idle_lp_01', true, 1 );
			
			parent.manage_ardat_arrow( true );
		}
		
		//theGame.witcherLog.AddMessage( "act_bow_beh_combat" );
		
		parent.LockEntryFunction(false);
	}
	event OnDeactivateBowBehSpells()
	{
		if ( !aiming )
		{
			deact_bow_beh_combat();
		}
	}
	
	event OnDeactivateBowSpells()
	{
		deact_bow_combat();
	}
	function deact_bow_combat()
	{
		parent.BreakAttachment();
		parent.euler = EulerAngles( 0, 0, 0 );		parent.euler.Yaw += 45;
		parent.CreateAttachment( thePlayer, 'r_weapon', , parent.euler );
		
		parent.manage_ardat_arrow( false, true );
		
		bowAnimation( 'man_npc_bow_effect_immobile_start_right', false, 10 );
	}
	
	entry function deact_bow_beh_combat()
	{
		var stupidArray 	: array< name >;
		var idlePose		: name;
	
		parent.LockEntryFunction(true);
		
		if ( thePlayer.IsInIdle() )
		{
			animsett.blendIn = 0.3;
			animsett.blendOut = 1;
			thePlayer.GetRootAnimatedComponent().PlaySlotAnimationAsync( 'locomotion_idle', 'PLAYER_SLOT', animsett );
			
			Sleep( 0.05	/ thePlayer.GetAnimationTimeMultiplier() );
			
			thePlayer.GetRootAnimatedComponent().PlaySlotAnimationAsync( '', 'PLAYER_SLOT', animsett );
		}
		
		stupidArray.Clear();
		stupidArray.PushBack( 'Gameplay' );
		thePlayer.ActivateAndSyncBehaviors( stupidArray );
		
		parent.BreakAttachment();
		parent.euler = EulerAngles( 0, 0, 0 );		parent.euler.Yaw += 45;
		parent.CreateAttachment( thePlayer, 'r_weapon', , parent.euler );
		
		parent.manage_ardat_arrow( false, true );
		
		//theGame.witcherLog.AddMessage( "deact_bow_beh_combat" );
		
		parent.LockEntryFunction(false);
	}
	
	
	entry function Ardat_Start()
	{
		var effect_entity 	: CEntity;
		var sound_ent 			: CEntity;
		var idlePose 			: name;
		var stupidArray 		: array< name >;
	
		parent.LockEntryFunction( true );
	
		parent.sound_t 			= (CEntityTemplate)LoadResourceAsync( "dlc\magicspellsrev\data\entities\dummy_light_ent.w2ent", 			true );
		parent.add_effs			= (CEntityTemplate)LoadResourceAsync( "dlc\magicspellsrev\data\ardat_bow\effects.w2ent", 				true );
		parent.arrow_t 			= (CEntityTemplate)LoadResourceAsync( "dlc\magicspellsrev\data\ardat_bow\ardat_arrow.w2ent", 			true );
		parent.arrow_effect_t 	= (CEntityTemplate)LoadResourceAsync( "dlc\magicspellsrev\data\ardat_bow\ardat_arrow_effects.w2ent", 	true );
		parent.effect_t 			= (CEntityTemplate)LoadResourceAsync( "dlc\magicspellsrev\data\ardat_bow\ardat_bow_effects.w2ent", 		true );
		//parent.effectRad_t		= (CEntityTemplate)LoadResourceAsync( "dlc\magicspellsrev\data\entities\blood_moon_form_rad.w2ent", 	true );
		
		parent.dummy = theGame.CreateEntity( parent.effect_t, parent.GetWorldPosition());
		parent.dummy.CreateAttachment( parent, , Vector( -0.23, 0, 1.1 ) );
		parent.dummy.AddTag('ardat_bow_string_dummy');
		
		parent.string_effect = theGame.CreateEntity( parent.effect_t, parent.GetWorldPosition());
		parent.string_effect.CreateAttachment( parent, , Vector( -0.23, 0, -1.1 ) );
		parent.string_effect.AddTag('ardat_bow_string_point');
		
		parent.middle_effect = theGame.CreateEntity( parent.effect_t, parent.GetWorldPosition());
		parent.middle_effect.CreateAttachment( parent, , Vector( -0.3, 0, 0 ) );
		parent.middle_effect.AddTag('ardat_bow_middle_point');
	
		parent.cant_interrupt = true;
		
		
		parent.PlayEffect('appear');
		parent.AddTimer('destroy_appear_eff', 1 / thePlayer.GetAnimationTimeMultiplier() );
		
		sound_ent = theGame.CreateEntity( parent.sound_t, parent.GetWorldPosition() );
		sound_ent.SoundEvent("magic_geralt_healing_loop");
		sound_ent.DestroyAfter(0.5);
		
		//parent.effectRad = theGame.CreateEntity( parent.effectRad_t, parent.GetWorldPosition() );
		//parent.effectRad.CreateAttachment( parent );
		
		parent.lock_input = true;
		
		if ( !thePlayer.IsInCombat() )
		{
			parent.BreakAttachment();
			parent.euler = EulerAngles( 0, 0, 0 );		parent.euler.Yaw += 45;
			parent.CreateAttachment( thePlayer, 'r_weapon', , parent.euler );
		}
		else
		{
			parent.CreateAttachment(thePlayer, 'l_weapon');
			bowAnimation( 'man_npc_bow_idle_lp_01', true, 1 );
		}
		
		thePlayer.BlockAllActions( 'MagicSpellsArdat', true, actionBlockingExceptions );
		
		animsett.blendIn = 0.5f;
		animsett.blendOut = 0.5f;
		GetMagicVigil().set_is_in_custom_anim ( true );
		thePlayer.GetRootAnimatedComponent().PlaySlotAnimationAsync( 'man_npc_bow_idle_to_holster_lp', 'PLAYER_SLOT', animsett );
		
		Sleep(0.5 / ( thePlayer.GetAnimationTimeMultiplier() + parent.int_time_mod ) );
		
		parent.weaponEntity.SetHideInGame( true );
		parent.SetHideInGame( false );
		
		Sleep(0.2 / ( thePlayer.GetAnimationTimeMultiplier() + parent.int_time_mod ) );
		
		//parent.DestroyEffect('appear');
		
		GetMagicVigil().set_is_in_custom_anim ( false );
		thePlayer.GetRootAnimatedComponent().PlaySlotAnimationAsync( '', 'PLAYER_SLOT', animsett );
		
		thePlayer.BlockAllActions( 'MagicSpellsArdat', false, actionBlockingExceptions );
		parent.lock_input = false;
		
		parent.cant_interrupt = false;
		
		if ( thePlayer.IsInCombat() )
		{
			parent.manage_ardat_arrow( true );
			
			stupidArray.Clear();
			stupidArray.PushBack( 'SpellsBehaviorArdat' );
			thePlayer.ActivateAndSyncBehaviors( stupidArray );
		}
		parent.ardat_bow_active = true;
		parent.LockEntryFunction( false );
	}
	
	timer function destroy_appear_eff( dt : float , id : int)
	{
		parent.DestroyEffect( 'appear' );
	}
	
	function bowAnimation( n : name, loop : bool, s : float, optional hack : bool )
	{
		if ( s == 10 )
		{
			//theGame.witcherLog.AddMessage( "ANIM = skip cancel" );
			parent.GetRootAnimatedComponent().SetAnimationSpeedMultiplier( s );
			parent.GetRootAnimatedComponent().PlaySkeletalAnimationAsync( n, loop );
			return;
		}
		else
		if ( hack )
		{
		}
		else
		{
			OnSetBehSpeedInternal( n );
		}
		
		bowSpeed = ( thePlayer.GetAnimationTimeMultiplier() - 1 ) + behSpeed;
		if ( parent.shoot_reload && parent.ardat_aiming )
		{
			bowSpeed += 0.1;
		}
		if ( parent.to_aiming && !parent.ardat_aiming )
		{
			bowSpeed -= 0.4;
		}
		if ( parent.to_aiming && parent.ardat_aiming )
		{
			bowSpeed -= 0.5;
		}
		
		parent.GetRootAnimatedComponent().SetAnimationSpeedMultiplier( bowSpeed );
		parent.GetRootAnimatedComponent().PlaySkeletalAnimationAsync( n, loop );
		
		//theGame.witcherLog.AddMessage( "ANIM = " + n + " | " + "BOW SPEED = " + RoundF( bowSpeed ) + " | BEH SPEED = " + RoundF( behSpeed ) );
		//theGame.witcherLog.AddMessage( "BOW SPEED = " + bowSpeed + " | BEH SPEED = " + behSpeed );
	}
	
	
	event OnAimingPressed()
	{
		if ( aiming )
		{
			if ( !parent.ardat_aiming )
			{
				//parent.effectRad.PlayEffect('radial');
			
				parent.canApplySlowmo		= false;
				parent.ardat_aiming		= true;
				quickShooting				= false;
				
				thePlayer.BlockAction( EIAB_Movement, 'MagicSpellsArdat' );
				
				if ( customTargetLock )
				{
					customTargetLock = false;
					//thePlayer.LockActorToTarget( false );
					
					//thePlayer.SetBIsInCombatAction( false );
				}
				
				if ( thePlayer.GetOrientationTarget() != OT_CustomHeading )
				{
					thePlayer.RemoveCustomOrientationTarget( 'MagicSpellsArdat' );
					thePlayer.AddCustomOrientationTarget( OT_CustomHeading, 'MagicSpellsArdat' );
				}
				
				thePlayer.playerAiming.StartAiming( spells_em_bolt() );
				parent.AddTimer('remove_aim_slowmo', 0.55 );
				parent.AddTimer('rotate_towards_camera_ardat', 0.0001f, true );
				
				parent.rotate_towards_target_ardat( false );
				
				if ( thePlayer.GetBehaviorVariable( 'bAimStop' ) == 1 )
				{
					startAiming();
				}
				
				parent.set_arrow_tags( true, parent.ardat_aiming );
			}
			else //if ( !shoot )
			{
				//parent.effectRad.StopEffect('radial');
			
				parent.ardat_aiming		= false;
				quickShot 					= false;
				quickShooting				= true;
				
				thePlayer.RemoveCustomOrientationTarget( 'MagicSpellsArdat' );
				thePlayer.AddCustomOrientationTarget( OT_Actor, 'MagicSpellsArdat' );
				
				nextShoot = false;
				
				thePlayer.playerAiming.StopAiming();
				parent.RemoveTimer( 'remove_aim_slowmo' );
				parent.RemoveTimer( 'rotate_towards_camera_ardat' );
				parent.RemoveTimer( 'animHack' );
				
				thePlayer.SetBehaviorVariable( 'bAimStop', 1 );
				bowAnimation( 'man_npc_bow_aim_to_idle_lp', true, 1 );
				
				parent.set_arrow_tags( true, parent.ardat_aiming );
			}
		}
	}
	
	var shouldWalk		: bool;
	event OnInputPressed()
	{
		shouldWalk = true;
	}
	event OnInputReleased()
	{
		shouldWalk = false;
	}
	
	event OnIdleStart()
	{
		var euler : EulerAngles;
	
		//theGame.witcherLog.AddMessage( "OnIdleStart" );
		
		idle = true;
		
		thePlayer.UnblockAction( EIAB_Movement, 'MagicSpellsArdat' );
		
		Deinit_ardat_aiming( true );
		
		parent.BreakAttachment();
		if ( thePlayer.IsInCombat() )
		{
			parent.CreateAttachment(thePlayer, 'l_weapon');
			bowAnimation( 'man_npc_bow_idle_lp_01', true, 1 );
		}
		else
		{
			parent.BreakAttachment();
			parent.euler = EulerAngles( 0, 0, 0 );		parent.euler.Yaw += 45;
			parent.CreateAttachment( thePlayer, 'r_weapon', , parent.euler );
			
			parent.GetRootAnimatedComponent().SetAnimationSpeedMultiplier( 10 );
			parent.GetRootAnimatedComponent().PlaySkeletalAnimationAsync( 'man_npc_bow_effect_immobile_start_right', false );
			
			parent.manage_ardat_arrow( false, true );
		}
	}
	
	event OnWalkStart()
	{
		//theGame.witcherLog.AddMessage( "START WALK" );
		parent.rotate_towards_target_ardat( false );
	}
	event OnWalkEnd()
	{
		//theGame.witcherLog.AddMessage( "CANCEL WALK" );
		checkStance();
	}
	
	function checkStance()
	{
		if ( thePlayer.GetBehaviorVariable( 'combatIdleStance' ) == 1 )
		{
			thePlayer.SetBehaviorVariable( 'npcPose', 0 );
		}
		else
		{
			thePlayer.SetBehaviorVariable( 'npcPose', 1 );
		}
	}
	
	var aimLoop 	: bool;
	var shoot		: bool;
	var idle		: bool;
	var walk		: bool;
	var nextShot	: bool;
	var ready 		: bool;
	var aimStart	: bool;
	var reload		: bool;
	
	event OnShootStart()
	{
		ShootStart();
	}
	entry function ShootStart()
	{
		shoot = true;
		parent.shoot_reload = shoot;
		
		actualShot();
		bowAnimation( 'man_npc_bow_shoot_to_aim', false, 1 );
		
		if ( parent.ardat_aiming )
		{
			//parent.AddTimer('animHack', 1.5 / ( bowSpeed + additionalSpeed ) );
		}
	}
	
	timer function animHack( dt : float , id : int)
	{
		bowAnimation( 'man_npc_bow_idle_aiming_01', true, 1, true );
	}
	
	event OnShootEnd()
	{
		if ( !parent.ardat_arrow.canPlayMainEffect )
		{
			parent.ardat_arrow.RemoveTimer('canPlayMainEffect');
			parent.ardat_arrow.canPlayMainEffectFunk();
		}
	
		shoot = false;
		parent.shoot_reload = shoot;
		
		bowAnimation( 'man_npc_bow_idle_aiming_01', true, 1, true );
		
		if ( !parent.ardat_aiming )
		{
			if ( quickShot )
			{
				if ( rotationEnded )
				{
					init_quickShot();
				}
			}
			else
			{
				thePlayer.SetBehaviorVariable( 'bAimStop', 1 );
				bowAnimation( 'man_npc_bow_aim_to_idle_lp', false, 1 );
			}
		}
	}
	
	
	function actualShot()
	{
		var shoot_pos 	: Vector;
		var tempVec	: Vector;
		
		theGame.GetEntityByTag('ardat_bow_middle_point').PlayEffect('shoot');
		theGame.GetEntityByTag('ardat_bow_middle_point').PlayEffect('shoot2');
		
		shoot_pos = thePlayer.GetBehaviorVectorVariable( 'lookAtTarget' );
		
		if ( parent.ardat_aiming )
		{
		}
		else
		{
			tempVec = parent.ardat_arrow.GetWorldPosition();
			shoot_pos = tempVec + ( shoot_pos - tempVec );
			shoot_pos.Z += RandRangeF( 0.2, -0.2 );
		}
		
		GetWitcherPlayer().DrainStamina( ESAT_FixedValue, parent.stamina_cost, parent.stamina_delay ); 
		
		parent.ardat_arrow.AddTag('ardat_arrow_fly_away');
		parent.ardat_arrow.RemoveTag('ardat_arrow_ready');
		parent.ardat_arrow.Init(thePlayer);
		parent.ardat_arrow.BreakAttachment();
		parent.ardat_arrow.ShootProjectileAtPosition(0, parent.fly_speed, shoot_pos );
		parent.ardat_arrow.DestroyAfter(10);
	}
	
	
	event OnAimLoopStart()
	{
		bowAnimation( 'man_npc_bow_idle_aiming_01', true, 1 );
		aimLoop = true;
	}
	event OnAimLoopEnd()
	{
		aimLoop = false;
	}
	
	
	var aiming 					: bool;
	var customTargetLock			: bool;
	var quickShooting				: bool;
	var shootingStarted			: bool;
	var quickShot					: bool;
	var preparingShot				: bool;
	var nextShoot					: bool;
	
	var aimShootingStarted		: bool;
	var aimShooting				: bool;
	

	event OnAimStart()
	{
		var bowAnim : name;
	
		//theGame.witcherLog.AddMessage( "OnAimStart" );
		
		ready 					= false;
		aimStart 				= true;
		parent.to_aiming		= true;
	
		
		if ( thePlayer.GetBehaviorVariable( 'combatIdleStance' ) == 1 )
		{
			//theGame.witcherLog.AddMessage( "OnAimStart" + " | " + " stance = " + thePlayer.GetBehaviorVariable( 'combatIdleStance' ) );
			bowAnim = 'man_npc_bow_idle_to_aim_rp';
		}
		else
		{
			//theGame.witcherLog.AddMessage( "OnAimStart" + " | " + " stance = " + thePlayer.GetBehaviorVariable( 'combatIdleStance' ) );
			bowAnim = 'man_npc_bow_idle_to_aim_lp';
		}
		
		
		bowAnim = 'man_npc_bow_idle_to_aim_lp';
		bowAnimation( bowAnim, false, 1 );
		parent.manage_ardat_arrow( true );
		
		parent.AddTimer('animHack', 1 / ( bowSpeed + additionalSpeed ) );
	}
	
	event OnAimEnd()
	{
		if ( !parent.ardat_arrow.canPlayMainEffect )
		{
			parent.ardat_arrow.RemoveTimer('canPlayMainEffect');
			parent.ardat_arrow.canPlayMainEffectFunk();
		}
	
		preparingShot 			= false;
		aimStart 				= false;
		ready 					= true;
		parent.to_aiming		= false;
	
		if ( quickShooting && rotationEnded )
		{
			init_quickShot();
			ready 			= false;
		}
	}
	timer function init_quickShot_timer( dt : float , id : int)
	{
	}
	
	
	function init_quickShot()
	{	
		//theGame.witcherLog.AddMessage( VecToString( thePlayer.GetBehaviorVectorVariable( 'lookAtTarget' ) ) );
	
		quickShot = false;
	
		thePlayer.RaiseEvent( 'Shoot' );
		
		if ( customTargetLock )
		{
			customTargetLock = false;
			//thePlayer.LockActorToTarget( false );
			
			//thePlayer.SetBIsInCombatAction( false );
		}
		parent.rotate_towards_target_ardat( false );
	}
	
	
	function fireQuickShot()
	{
		prepare_quickShot();
	
		if ( thePlayer.GetBehaviorVariable( 'bAimStop' ) == 1 )
		{
			startAiming();
		}
	}
	
	function Init_ardat_aiming( optional aimingManual : bool )
	{
		/*
		if ( aimingManual && parent.shoot_reload )
		{
			
			return;
		}
		*/
		
		if ( quickShooting )
		{
			fireQuickShot();
		}
		
		if ( parent.ardat_aiming && !aimingManual )
		{
			thePlayer.RaiseEvent( 'Shoot' );
		}
		
		if ( !shootingStarted )
		{
			Init_ardat_aiming_Shooting();
		}
		
		/*
		if ( theInput.IsActionPressed( 'Sprint' ) )
		{
			OnAimingPressed();
		}
		*/
		
		if ( aimingManual )
		{
			OnAimingPressed();
		}
	}
	
	entry function Init_ardat_aiming_Shooting()
	{
		GetMagicVigil().set_is_in_custom_anim ( true );
	
		Init_ardat_aiming_common();

		shootingStarted 			= true;
		quickShooting				= true;
		
		Sleep( 0.1 );
		
		thePlayer.SetBehaviorVariable( 'isRoyalArcher', 1 );
		
		if ( !parent.ardat_aiming )
		{
			prepare_quickShot();
		}
	}
	function Init_ardat_aiming_common()
	{
		thePlayer.OnCombatActionEnd();
	
		//thePlayer.AddAnimEventChildCallback( parent,	'Dodge',							'OnDodgeAnimationArdat'	);
		thePlayer.AddAnimEventChildCallback( parent,	'TakeBowArrow',					'OnTakeBowArrow'			);
		thePlayer.AddAnimEventChildCallback( parent,	'ShootProjectile',				'OnShootProjectile'		);
	
		aiming 					= true;

		thePlayer.PushState('camera_ardat_state');

		parent.Register_Ardat_Keys_Aim();

		thePlayer.RaiseForceEvent('ForceIdle');
		thePlayer.BlockAllActions( 'MagicSpellsArdat', true, actionBlockingExceptions );
		thePlayer.BlockAction( EIAB_Movement, 'MagicSpellsArdat' );
		thePlayer.BlockAction( EIAB_RunAndSprint, 'MagicSpellsArdat' );

		parent.ardat_bow_spell_init_beh( true );

		parent.BreakAttachment();
		parent.CreateAttachment(thePlayer, 'l_weapon');
		
		if ( !parent.ardat_arrow )
		{
			parent.manage_ardat_arrow(true);
		}

		FactsAdd("spellsArdatBowAiming",, -1 );
		theGame.CreateNoSaveLock( "ArdatBowAiming", parent.saveLockId, false, false );

		startAiming();
	}
	
	function startAiming()
	{
		preparingShot = true;
	
		thePlayer.SetBehaviorVariable( 'bAimStop', 0 );
		thePlayer.RaiseForceEvent( 'Aim' );
	}
	function prepare_quickShot()
	{
		quickShot = true;
		customTargetLock = false;
		
		parent.actor = NULL;
		thePlayer.UpdateDisplayTarget( true );
		parent.actor = (CActor)thePlayer.GetDisplayTarget();
		if ( !spells_checkAttitude( parent.actor ) )
		{
			parent.actor = NULL;
		}
		
		if ( !thePlayer.IsHardLockEnabled() )
		{
			if ( parent.actor )
			{
				//customTargetLock = true;
				//thePlayer.LockActorToTarget( true );
				
				//thePlayer.SetBIsInCombatAction( true );
				//thePlayer.SetBehaviorVariable( 'combatActionType', 4, true );
				
				thePlayer.RemoveCustomOrientationTarget( 'MagicSpellsArdat' );
				thePlayer.AddCustomOrientationTarget( OT_CustomHeading, 'MagicSpellsArdat' );
			}
			else
			{
				parent.camDir = theCamera.GetCameraDirection();
				thePlayer.RemoveCustomOrientationTarget( 'MagicSpellsArdat' );
				thePlayer.AddCustomOrientationTarget( OT_CameraOffset, 'MagicSpellsArdat' );
			}
		}
		
		if ( !parent.ardat_aiming )
		{
			rotationEnded = false;
			parent.rotate_towards_target_ardat( true );
		}
	}
	
	var rotationEnded : bool;
	event OnMARotationEnd( requestName : name, notify : EMovementAdjustmentNotify )
	{
		if ( quickShot && !parent.shoot_reload && !aimStart )
		{
			init_quickShot();
			ready 			= false;
		}
	
		rotationEnded = true;
		//theGame.witcherLog.AddMessage( "OnMARotationEnd" );
	}
	
	event OnSetBehSpeed( speed : float )
	{
		thePlayer.SetBehaviorVariable( 'AttackType', speed );
	}
	event OnSetBehSpeedInternal( anim : name, optional fromFocus : bool )
	{
		var speed : float;
		/*
		if ( fromFocus )
		{
			behSpeed 	= lastSpeed + additionalSpeed;
			
			parent.GetRootAnimatedComponent().SetAnimationSpeedMultiplier( behSpeed );
			thePlayer.SetBehaviorVariable( 'AttackType', behSpeed );
			
			return true;
		}
		*/
		switch( anim )
		{
			case 'man_npc_bow_shoot_to_aim':
			{
				if ( parent.ardat_aiming )
				{
					speed = 1.1;
				}
				else
				{
					speed = 1.3;
				}
			}
			break;
			case 'man_npc_bow_idle_aiming_01':
			{
				speed = 1;
			}
			break;
			case 'man_npc_bow_aim_to_idle_lp':
			{
				if ( parent.ardat_aiming )
				{
					speed = 1.5;
				}
				else
				{
					speed = 1.5;
				}
			}
			break;
			case 'man_npc_bow_idle_lp_01':
			{
				speed = 1;
			}
			break;
			case 'man_npc_bow_idle_to_aim_lp':
			{
				if ( parent.ardat_aiming )
				{
					speed = 2.50;
				}
				else
				{
					speed = 2.25;
				}
			}
			break;
			default: speed = 1;	
			break;
		}
		
		
		lastSpeed 	= speed;

		behSpeed 	= speed + additionalSpeed;
		
		if ( fromFocus )
		{
		
			behSpeed 	= lastSpeed + additionalSpeed;
			
			parent.GetRootAnimatedComponent().SetAnimationSpeedMultiplier( behSpeed );
			
			//theGame.witcherLog.AddMessage( "lastSpeed = " + lastSpeed + " | " + "behSpeed = " + behSpeed );
		}
		
		thePlayer.SetBehaviorVariable( 'AttackType', behSpeed );
	}
	
	
	event OnSlowMo_aim( value : bool )
	{
		var slowTime		: float;
		var tell 			: bool;
		
		tell = false;
		
		slowTime = 0.3;
		
		additionalSpeed = 0;
		theGame.RemoveTimeScale( theGame.GetTimescaleSource(ETS_FinisherInput) );
		
		if ( value )
		{
			theGame.SetTimeScale( slowTime, theGame.GetTimescaleSource(ETS_FinisherInput), theGame.GetTimescalePriority(ETS_FinisherInput), false );
			if ( !thePlayer.HasBuff( EET_Blizzard ) && !thePlayer.HasBuff( EET_EyeOfTheStorm ) )
			{
				additionalSpeed = ClampF( additionalSpeed, 2, 1 / theGame.GetTimeScale() );
				//additionalSpeed = 1 / theGame.GetTimeScale();
				tell = true;
			}
		}
		
		OnSetBehSpeedInternal( 'nope', true );
	}
	
	
	event OnDeinit_ardat_aiming( optional smooth : bool )
	{
		Deinit_ardat_aiming( smooth );
	}
	
	entry function Deinit_ardat_aiming( optional smooth : bool, optional dodge : bool )
	{
		var idlePose : name;
	
		//thePlayer.RemoveAnimEventChildCallback( parent,	'Dodge'			);
		thePlayer.RemoveAnimEventChildCallback( parent,	'TakeBowArrow'	);
		thePlayer.RemoveAnimEventChildCallback( parent,	'ShootProjectile'	);
	
		thePlayer.GetRootAnimatedComponent().PlaySlotAnimationAsync( '', 'PLAYER_SLOT', animsett );
	
		thePlayer.playerAiming.StopAiming();
		if ( 	!thePlayer.IsSwimming()
			&&	!theGame.IsDialogOrCutscenePlaying() 
			&& 	!thePlayer.IsInNonGameplayCutscene()
			&& 	!thePlayer.IsInGameplayScene()
			&& 	!theGame.IsCurrentlyPlayingNonGameplayScene() 
			)
		{
			if ( thePlayer.IsInCombat() )
			{
				thePlayer.GotoState('Combat');
				thePlayer.SetPlayerCombatStance( PCS_AlertNear, true );
			}
			else
			{
				thePlayer.GotoState('Exploration');
			}
		}
		
		parent.RemoveTimer( 'remove_aim_slowmo' );
		
		thePlayer.BlockAllActions( 'MagicSpellsArdat', false );
		
		//parent.effectRad.StopEffect('radial');
		
		parent.to_aiming			= false;
		parent.lock_input 		= false;
		parent.canApplySlowmo 	= false;
		parent.ardat_aiming		= false;
		parent.shoot_reload		= false;
		
		aimShootingStarted		= false;
		aimShooting				= false;
		
		shoot						= false;
		
		aiming 					= false;
		shootingStarted			= false;
		quickShooting				= false;
		quickShot					= false;
		preparingShot				= false;
		nextShoot 					= false;
		if ( customTargetLock )
		{
			customTargetLock = false;
			//thePlayer.LockActorToTarget( false );
			
			//thePlayer.SetBIsInCombatAction( false );
		}

		FactsRemove( "spellsArdatBowAiming" );
		theGame.ReleaseNoSaveLock( parent.saveLockId );

		parent.RemoveTimer( 'rotate_towards_camera_ardat' );
		parent.rotate_towards_target_ardat( false );
		parent.RemoveTimer( 'animHack' );
		
		
		parent.UnRegister_Ardat_Keys_Aim();

		thePlayer.SetBehaviorVariable( 'bAimStop', 1 );
		parent.ardat_bow_spell_init_beh( false );
		
		if ( thePlayer.IsInCombat() )
		{
			parent.CreateAttachment(thePlayer, 'l_weapon');
			bowAnimation( 'man_npc_bow_idle_lp_01', true, 1 );
			
			//parent.manage_ardat_arrow( true );
		}
		else
		{
			parent.BreakAttachment();
			parent.euler = EulerAngles( 0, 0, 0 );		parent.euler.Yaw += 45;
			parent.CreateAttachment( thePlayer, 'r_weapon', , parent.euler );
			
			bowAnimation( 'man_npc_bow_effect_immobile_start_right', false, 10 );
			
			parent.manage_ardat_arrow( false );
		}

		GetMagicVigil().set_is_in_custom_anim ( true );
		
		if ( smooth )
		{
			/////////////
			if ( thePlayer.GetCombatIdleStance() == 0.f ) { idlePose = 'man_npc_bow_idle_rp_01'; } else { idlePose = 'man_npc_bow_idle_lp_01'; }

			animsett.blendIn = 0.2;
			animsett.blendOut = 1;
			thePlayer.GetRootAnimatedComponent().PlaySlotAnimationAsync( idlePose, 'PLAYER_SLOT', animsett );
			
			animsett.blendIn = 0.2;
			thePlayer.GetRootAnimatedComponent().PlaySlotAnimationAsync( idlePose, 'PLAYER_SLOT', animsett );

			Sleep( 0.05 / thePlayer.GetAnimationTimeMultiplier() );

			thePlayer.GetRootAnimatedComponent().PlaySlotAnimationAsync( '', 'PLAYER_SLOT', animsett );
			/////////////
		}
		if ( dodge )
		{
			ardat_bow_signal_evade();
		}
		
	}
	
	timer function animHack2( dt : float , id : int)
	{
		bowAnimation( 'man_npc_bow_idle_lp_01', true, 1 );
	}
	
	
	event OnTakeBowArrow( animEventName : name, animEventType : EAnimationEventType, animInfo : SAnimationEventAnimInfo )
	{
		parent.manage_ardat_arrow( true );
	}
	event OnShootProjectile( animEventName : name, animEventType : EAnimationEventType, animInfo : SAnimationEventAnimInfo )
	{
	}
	
	
	event OnDodgeAnimationArdat( animEventName : name, animEventType : EAnimationEventType, animInfo : SAnimationEventAnimInfo )
	{
		if ( animEventType == AET_DurationStart )
		{	
			//theGame.witcherLog.AddMessage( "AET_DurationStart" );
		
			parent.lock_input = true;
			parent.RemoveTimer('disable_lock');
		}
		else
		if ( animEventType == AET_DurationEnd )
		{	
			//theGame.witcherLog.AddMessage( "AET_DurationEnd" );
		
			if ( parent.ardat_bow_active )
			{
				parent.cant_interrupt = false;
				thePlayer.ActionCancelAll();
				thePlayer.SetBIsCombatActionAllowed( true );
				parent.AddTimer('disable_lock', 0.2f );
			}
		}
	}
	
	
	event OnArdatDodge( action : SInputAction )
	{
		if ( IsPressed(action) /*&& ( !parent.lock_input || parent.allow_int_evade )*/ )
		{
			parent.dodge_type = 'spells_dodge';
			ardat_bow_evade();
		}
	}
	event OnArdatRoll( action : SInputAction )
	{
		if ( IsPressed(action) /*&& ( !parent.lock_input || parent.allow_int_evade )*/ )
		{
			parent.dodge_type = 'spells_roll';
			ardat_bow_evade();
		}
	}
	event OnArdatGuard( action : SInputAction )
	{
		if ( IsPressed(action) /*&& ( !parent.lock_input || parent.allow_int_evade )*/ )
		{
			ardat_bow_guard();
		}
	}
	
	function ardat_bow_evade()
	{
		parent.cant_interrupt = true;
		Deinit_ardat_aiming( true, true );
	}
	function ardat_bow_signal_evade()
	{
		GetMagicVigil().AddTimer( parent.dodge_type, 0.f );
	}
	function ardat_bow_guard()
	{
		Deinit_ardat_aiming( true );
		
		if ( thePlayer.bLAxisReleased )
			thePlayer.ResetRawPlayerHeading();
		
		thePlayer.AddCounterTimeStamp(theGame.GetEngineTime());	
		thePlayer.SetGuarded(true);				
		thePlayer.OnPerformGuard();
	}
	
	
	event OnArdatLightAttack_roll()	{ ardat_bow_light_attack(); }
	event OnArdatHeavyAttack_roll()	{ ardat_bow_heavy_attack(); }
	
	event OnArdatLightAttack( action : SInputAction )
	{
		if ( IsPressed(action) && !parent.lock_input  )
		{
			ardat_bow_light_attack();
		}
	}
	event OnArdatLightAttack2( action : SInputAction )
	{
		var switchAttack : bool;
		
		switchAttack = ShouldSwitchAttack();
		
		if ( IsPressed(action) && !parent.lock_input )
		{
			if ( switchAttack )
			{
				ardat_bow_heavy_attack();
			}
			else
			{
				ardat_bow_light_attack();
			}
		}
		
	}
	function ardat_bow_light_attack()
	{
		if ( thePlayer.GetBIsInputAllowed() 
			&& !GetWitcherPlayer().IsCastingSign()  
			&& thePlayer.GetBIsCombatActionAllowed() 
			&& !thePlayer.IsGuarded()
			&& thePlayer.GetCurrentStateName() != 'camera_wildhunt_evade'
			&& !thePlayer.IsCrossbowHeld()
			&& thePlayer.GetCurrentStateName() != 'CAAnimation'
			&& !GetMagicVigil().performingDodge
			&& !GetBloodForm()
			)
		{
			/*if ( parent.ardat_aiming )
			{
				if ( parent.input_pressed )
				{
					parent.MoveReleasedSpells( true );
				}
				else
				if ( !parent.shoot_reload )
				{
					parent.Ardat_Shoot( 0.f );
				}
			}
			else
			{*/
				if ( thePlayer.GetIsSprinting() || thePlayer.GetIsRunning() )
				{
					//theGame.witcherLog.AddMessage( "SPRINT OR RUN" );
					stoprunandaim();
				}
				else
				{
					Init_ardat_aiming();
				}
				
			//}
		}
	}
	
	entry function stoprunandaim( optional aimingManual : bool )
	{
		parent.LockEntryFunction(true);
		
		thePlayer.StopRun();
		thePlayer.RemoveTimer( 'SprintingTimer' );
		
		thePlayer.BlockAction( EIAB_Movement, 'MagicSpellsArdat' );
		thePlayer.BlockAction( EIAB_RunAndSprint, 'MagicSpellsArdat' );
		
		thePlayer.PushState('camera_ardat_state');
		
		thePlayer.ActionCancelAll();
		thePlayer.SetBIsCombatActionAllowed( true );
		//thePlayer.RaiseForceEvent('ForceIdle');
		thePlayer.GetRootAnimatedComponent().RaiseBehaviorForceEvent( 'ForceIdle' );
		Sleep(0.1);
		parent.LockEntryFunction(false);
		Init_ardat_aiming( aimingManual );
	}
	
	event OnArdatHeavyAttack( action : SInputAction )
	{
		if ( IsPressed(action) && !parent.lock_input )
		{
			ardat_bow_heavy_attack();
		}
	}
	event OnArdatHeavyAttack2( action : SInputAction )
	{
		if ( IsPressed(action) && !parent.lock_input )
		{
			ardat_bow_heavy_attack();
		}
	}
	function ardat_bow_heavy_attack()
	{
		if ( thePlayer.GetBIsInputAllowed() 
			&& !GetWitcherPlayer().IsCastingSign()  
			&& thePlayer.GetBIsCombatActionAllowed() 
			&& !thePlayer.IsGuarded()
			&& thePlayer.GetCurrentStateName() != 'camera_wildhunt_evade'
			&& !thePlayer.IsCrossbowHeld()
			&& thePlayer.GetCurrentStateName() != 'CAAnimation'
			&& !GetMagicVigil().performingDodge
			&& !GetBloodForm()
			)
		//if ( !thePlayer.IsGuarded() 
		//	&& thePlayer.GetCurrentStateName() != 'camera_wildhunt_evade'
		{
			//if ( aiming )
			//{
			//	Deinit_ardat_aiming( true );
			//}
			//else
			//{
				//Ardat_Cancel();
			//	OnAimingPressed();
			//}
			
			if ( thePlayer.GetIsSprinting() || thePlayer.GetIsRunning() || thePlayer.GetIsWalking() )
			{
				//theGame.witcherLog.AddMessage( "SPRINT OR RUN" );
				//stoprunandaim( true );
				thePlayer.StopRun();
				thePlayer.GetMovingAgentComponent().ResetMoveRequests();
				thePlayer.RemoveTimer( 'SprintingTimer' );
				
				thePlayer.BlockAction( EIAB_Movement, 'MagicSpellsArdat' );
				thePlayer.BlockAction( EIAB_RunAndSprint, 'MagicSpellsArdat' );
				
				thePlayer.PushState('camera_ardat_state');
				
				thePlayer.ActionCancelAll();
				thePlayer.SetBIsCombatActionAllowed( true );
				//thePlayer.RaiseForceEvent('ForceIdle');
				thePlayer.GetRootAnimatedComponent().RaiseBehaviorForceEvent( 'ForceIdle' );
				
				Init_ardat_aiming( true );
			}
			else
			{
				
				Init_ardat_aiming( true );
			}
		}
	}
	
	event OnArdatCancel()
	{
		Ardat_Cancel();
	}

	entry function Ardat_Cancel()
	{
		var stupidArray 	: array< name >;
		var sound_ent		: CEntity;
	
		parent.LockEntryFunction( true );
	
		parent.exitArdat				= true;
		parent.cant_interrupt 		= true;
		parent.destr_eff_played 		= true;
		//parent.Destroy_effect();
	
		parent.lock_input = true;
		
		thePlayer.BlockAllActions( 'MagicSpellsArdat', true, actionBlockingExceptions );
		
		sound_ent = theGame.CreateEntity( parent.sound_t, parent.GetWorldPosition() );
		sound_ent.SoundEvent("magic_geralt_healing_loop");
		sound_ent.DestroyAfter(0.5);
		
		parent.ardat_bow_spell_init_beh( false );
		
		animsett.blendIn = 0.5f;
		animsett.blendOut = 0.5f;
		GetMagicVigil().set_is_in_custom_anim ( true );
		thePlayer.GetRootAnimatedComponent().PlaySlotAnimationAsync( 'man_npc_bow_idle_to_holster_lp', 'PLAYER_SLOT', animsett );
		
		Sleep( 0.5 / thePlayer.GetAnimationTimeMultiplier() );
		
		parent.weaponEntity.SetHideInGame( false );
		parent.DestroyAllEffects();
		//parent.SetHideInGame( true );
		parent.PlayEffect('disappear');
		
		Sleep( 0.2 / thePlayer.GetAnimationTimeMultiplier() );
		
		GetMagicVigil().set_is_in_custom_anim ( false );
		thePlayer.GetRootAnimatedComponent().PlaySlotAnimationAsync( '', 'PLAYER_SLOT', animsett );
		parent.DestroyArdat( true );
		parent.AddTimer('force_teleport', 0.5 );
		
		parent.lock_input = false;
		parent.cant_interrupt = false;
		
		///////////////
		stupidArray.Clear();
		stupidArray.PushBack( 'Gameplay' );
		thePlayer.ActivateAndSyncBehaviors( stupidArray );
		////////////////
		
		if ( 	!thePlayer.IsSwimming()
			&&	!theGame.IsDialogOrCutscenePlaying() 
			&& 	!thePlayer.IsInNonGameplayCutscene()
			&& 	!thePlayer.IsInGameplayScene()
			&& 	!theGame.IsCurrentlyPlayingNonGameplayScene() 
			
			&& 	thePlayer.IsInCombat() 
			)
		{
			thePlayer.GotoState('Combat');
			thePlayer.SetPlayerCombatStance( PCS_AlertNear, true );
		}
		
		parent.BreakAttachment();
		parent.euler = EulerAngles( 0, 0, 0 );		parent.euler.Yaw += 45;
		parent.CreateAttachment( thePlayer, 'r_weapon', , parent.euler );
		
		parent.exitArdat				= false;
		
		parent.LockEntryFunction( false );
	}
	
	
	event OnArdatCancelForce()
	{
		parent.RemoveTimer('checking_ardat');
		Ardat_Cancel_Force();
	}
	entry function Ardat_Cancel_Force()
	{
		var stupidArray : array< name >;
	
		parent.LockEntryFunction( true );
	
		parent.exitArdat				= true;
	
		parent.cant_interrupt = true;
		parent.destr_eff_played = true;
		//parent.Destroy_effect();
		parent.destr_eff_played = true;
	
		parent.lock_input = true;
		
		//thePlayer.BlockAllActions( 'MagicSpellsArdat', true, actionBlockingExceptions );
		
		parent.ardat_bow_spell_init_beh( false );
		
		parent.weaponEntity.SetHideInGame( false );
		parent.DestroyAllEffects();
		//parent.SetHideInGame( true );
		parent.PlayEffect('disappear');
		
		parent.DestroyArdat( true );
		parent.AddTimer('force_teleport', 0.5 );
		
		parent.lock_input = false;
		parent.cant_interrupt = false;
		
		animsett.blendIn = 1;
		animsett.blendOut = 1;
		thePlayer.GetRootAnimatedComponent().PlaySlotAnimationAsync( 'locomotion_idle', 'PLAYER_SLOT', animsett );
		
		animsett.blendIn = 1;
		thePlayer.GetRootAnimatedComponent().PlaySlotAnimationAsync( 'locomotion_idle', 'PLAYER_SLOT', animsett );

		if ( !theGame.IsDialogOrCutscenePlaying() )
		{
			Sleep( 0.05 / thePlayer.GetAnimationTimeMultiplier() );
		}
		
		thePlayer.GetRootAnimatedComponent().PlaySlotAnimationAsync( '', 'PLAYER_SLOT', animsett );
		
		///////////////
		stupidArray.Clear();
		stupidArray.PushBack( 'Gameplay' );
		thePlayer.ActivateAndSyncBehaviors( stupidArray );
		////////////////
		
		if ( 	!thePlayer.IsSwimming()
			&&	!theGame.IsDialogOrCutscenePlaying() 
			&& 	!thePlayer.IsInNonGameplayCutscene()
			&& 	!thePlayer.IsInGameplayScene()
			&& 	!theGame.IsCurrentlyPlayingNonGameplayScene()
			
			&&  thePlayer.IsInCombat()
			)
		{
			thePlayer.GotoState('Combat');
			thePlayer.SetPlayerCombatStance( PCS_AlertNear, true );
		}
		
		/*
		parent.BreakAttachment();
		parent.euler = EulerAngles( 0, 0, 0 );		parent.euler.Yaw += 45;
		parent.CreateAttachment( thePlayer, 'r_weapon', , parent.euler );
		*/
		
		parent.exitArdat				= false;
		
		parent.LockEntryFunction( false );
	}
	
	timer function force_teleport( dt : float , id : int)
	{
		parent.Teleport( parent.GetWorldPosition() + Vector( 0, 0, -10 ) );
	}


	private function ShouldSwitchAttack():bool
	{
		var outKeys : array<EInputKey>;	
		
		if ( theInput.LastUsedPCInput() )
		{		
			theInput.GetPCKeysForAction('PCAlternate',outKeys);
			if ( outKeys.Size() > 0 )
			{
				if ( theInput.IsActionPressed('PCAlternate') )
				{
					return true;
				}
			}
		}
		return false;
	}
	
	
}



