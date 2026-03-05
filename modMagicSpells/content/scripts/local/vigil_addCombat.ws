enum EAttackNumSpells
{
	EATNS_Attack1,
	EATNS_Attack2,
	EATNS_Attack3,
	EATNS_Attack4,
	EATNS_Attack5,
	EATNS_Attack6,
	EATNS_Attack7,
	EATNS_Attack8,
	EATNS_Attack9,
	EATNS_Attack10,
	EATNS_Attack11,
	EATNS_Attack12,
	EATNS_Attack13,
	EATNS_Attack14,
	EATNS_Attack15,
	EATNS_Attack16,
	EATNS_Attack17,
	EATNS_Attack18,
	EATNS_Attack19,
	EATNS_Attack20,
	EATNS_Attack21,
	EATNS_Attack22,
	EATNS_Attack23,
	EATNS_Attack24,
	EATNS_Attack25,
	EATNS_Attack26,
	EATNS_Attack27,
	EATNS_Attack28,
	EATNS_Attack29,
	EATNS_Attack30,
	EATNS_Attack31,
	EATNS_Attack32,
	EATNS_Attack33,
	EATNS_Attack34,
	EATNS_Attack35,
	EATNS_Attack36,
	EATNS_None
}







//spawn(axe1h,,,,30



function Spells_canInitAddCombat() : bool
{
	var sword_id 		: SItemUniqueId;
	
	sword_id = thePlayer.GetInventory().GetCurrentlyHeldSword();

	return		is_holding_sword_spells()
			&&	thePlayer.GetCurrentStateName() != 'CombatFists' 
			&&	StrContains( thePlayer.GetInventory().GetItemName( sword_id ), "Guandao" )
			;
}

function Spells_canDeInitAddCombat() : bool
{
	return		!is_holding_sword_spells()
			||	thePlayer.GetCurrentStateName() == 'CombatFists' 
			||	thePlayer.IsSwimming()
			|| 	thePlayer.GetWeaponHolster().IsOnTheMiddleOfHolstering()
			//||	thePlayer.HasBuff( EET_LukatielSword )
			|| 	GetAssassinChain()
			//||	GetMagicVigil().is_inside_energy
			//|| 	GetMagicVigil().is_inside_veil
			|| 	GetBloodForm()
			|| 	thePlayer.IsUsingBoat()
			|| 	thePlayer.IsUsingHorse()
			|| 	thePlayer.IsUsingVehicle()
			||	thePlayer.GetCurrentStateName()== 'Meditation' 
			|| 	thePlayer.GetCurrentStateName()== 'MeditationWaiting' 
			|| 	thePlayer.GetCurrentStateName()== 'W3EEMeditation' 
			||	thePlayer.GetCurrentStateName()== 'AlchemyBrewing'
			;
}

function GetMagicAddCombat() : W3MagicCombat
{
	var combatant 			 : W3MagicCombat;
	
	combatant = (W3MagicCombat)theGame.GetEntityByTag( 'W3MagicCombat' );
	return combatant;
}

enum ESpellsAnimType
{
	ATS_None,
	ATS_HeavySlash,
	ATS_Thrust,
	ATS_Far,
	ATS_Special,
	ATS_ShieldAttack,
	ATS_SpearThrow,
	ATS_Charge,
	ATS_Combo,
	ATS_ComboBlades,
	ATS_SweepBlades,
	ATS_ChargedAttackBlades,
	ATS_RightHandAttack,
	ATS_LeftHandAttack,
	ATS_BothHandsAttack,
	ATS_HeavyRHandAttack,
	ATS_ShortCombo
}
statemachine class W3MagicCombat extends CGameplayEntity
{
	var actorTarget												: CActor;
	var active													: bool;
	var doubleTap												: bool;
	var pressTimeL, pressTimeH, doubleTap_window				: float;
	var speedID													: int;
	var farAttack, vanillaLspecial, vanillaHspecial 			: bool;
	var towardsTarget, slidingTo, approaching					: bool;
	var minSlideDistance										: float;
	var animType												: ESpellsAnimType;
	var beh_activated											: bool;
	var shield 													: SpellsSummonedShield;
	var theta_weapon											: CEntity;
	var shield_activated										: bool;
	var shield_template											: CEntityTemplate;
	var shield_templateIce										: CEntityTemplate;
	var theta_weapon_template									: CEntityTemplate;
	var curAttAngle												: float;
	var forcedInd												: int;
	var forcedSpeed												: float;
	var enableForced											: bool;
	var offsetHeading											: float;
	var canPerformAttack										: bool;
	var bufferedAction											: ESpellsAnimType;
	var shouldAttachBack										: bool;
	var spearThrow_template 									: CEntityTemplate;
	var addEffects_template 									: CEntityTemplate;
	var invulnerable, collDisabled, finisherInProgress			: bool;
	var wasInBeh												: bool;	
	var animTimeStartDebug										: float;
	var r_blade,l_blade, r_bladeA,l_bladeA						: CEntity;	
	var bladesAttachedToHands									: bool;
	var comboBladesInd1, comboBladesInd2, comboBladesInd3		: int;
	var bladeAttack, bladeAttackProcess							: bool;
	var queuedbutton											: name;
	var bladesAttAngles											: float;
	var bladesBehavior											: bool;
	var slidingSpeed											: float;
	var staminaCostSp											: float;
	var bladesInterruptedBySp									: bool;
	var exitingBeh												: bool;

	event OnSpells_canDeInitAddCombat_Spear(){}

	function SetBladesInterruptedBySp()
	{
		bladesInterruptedBySp = true;
	}
	
	function SetBladeAttackEnd_Spells()
	{
		slidingTo = false;
		//bladeAttack = false;
		/*
		if ( queuedbutton != 'None' && GetCurrentStateName() == 'Magic_AdditionalCombat_Blades' 
			&& !thePlayer.IsDoingSpecialAttack( false ) && !thePlayer.IsDoingSpecialAttack( true ) )
		{
			bladeAttack = false;
			if ( queuedbutton == 'la' 	)	{ OnEventMCombatLightAttack(); 		}
			if ( queuedbutton == 'laDT' )	{ OnEventMCombatLightAttackDtap(); 	}
			if ( queuedbutton == 'ha' 	)	{ OnEventMCombatHeavyAttack(); 		}
			if ( queuedbutton == 'haDT' )	{ OnEventMCombatHeavyAttackDtap(); 	}
		}
		*/
	}
	
	function SetAnimTimeStart_Spells( val : float )
	{
		animTimeStartDebug = val;
	}
	
	function GetAnimTimeStart_Spells( val : float )
	{
		animTimeStartDebug = val;
	}
	
	function ForceIndexAnim_SpellsBladesCombo( ind1 : int, ind2 : int, optional ind3 : int )
	{
		comboBladesInd1 = ind1;
		comboBladesInd2 = ind2;
		comboBladesInd3 = ind3;
	}
	
	function ForceIndexAnim_Spells( ind : int, optional speed : float, optional disable : bool )
	{
		forcedInd = ind;
		forcedSpeed = speed;
		enableForced = true;
		if ( disable )
		{
			enableForced = false;
		}
	}
	
	event OnSpawned( spawnData : SEntitySpawnData )
	{
		exitingBeh = false;
	
		doubleTap_window = 0.4;
		speedID = -1;
		
		beh_activated = false;
		farAttack = false;
		
		thePlayer.AddAnimEventChildCallback( this,	'StartAttack_spells',							'OnStartAttackSpells');
		thePlayer.AddAnimEventChildCallback( this,	'EndAttack_spells',								'OnEndAttackSpells');
		thePlayer.AddAnimEventChildCallback( this,	'SlideToTargetSpells',							'OnSlideToTargetSpells');
		thePlayer.AddAnimEventChildCallback( this,	'ProcessAttackSpells',							'OnProcessApproachAttackSpells');
		thePlayer.AddAnimEventChildCallback( this,	'ProcessAttackSpells_spells_rescale',			'OnProcessSpellsRescaleAnim');
		//thePlayer.AddAnimEventChildCallback( this,	'AllowBlend',									'OnAllowBlendSpells');
		thePlayer.AddAnimEventChildCallback( this,	'EndAttackShield_spells',						'OnEndAttackShield_spells');
		//thePlayer.AddAnimEventChildCallback( this,	'SpearThrowSpells',								'OnSpearThrowSpells');
		
		
		AddTimer('main_watching', 0.01, true );
		
		GotoState('Magic_AdditionalCombat_WaitingState');
	}
	timer function main_watching( deltaTime : float , id : int)
	{
		//// spear anims
		/*
		if ( Spells_canInitAddCombat() && !thePlayer.GetWeaponHolster().IsOnTheMiddleOfHolstering() )
		{
			if ( !active )
			{
				GotoState( 'Magic_AdditionalCombat' );
			}
		}
		else if ( !Spells_canInitAddCombat() && !thePlayer.GetWeaponHolster().IsOnTheMiddleOfHolstering() )
		{
			if ( active )
			{
				GotoState( 'Magic_AdditionalCombat_exitState' );
			}
		}
		*/
		
		if ( wasInBeh && thePlayer.GetBehaviorGraphInstanceName() != 'SpellsSpearBehavior' &&  animType != ATS_None  )
		{
			//theGame.witcherLog.AddMessage("<font size=\"40\">" + thePlayer.GetAnimationTimeMultiplier() + "</font>"  );
			OnAttackInterruptHit();
		}
		
		if ( active )
		{
			thePlayer.GetInventory().GetItemEntityUnsafe(thePlayer.GetInventory().GetItemFromSlot('r_weapon')).DestroyAllEffects();
			thePlayer.GetInventory().GetItemEntityUnsafe(thePlayer.GetInventory().GetItemFromSlot('r_weapon')).SetHideInGame( true );
		
			if ( Spells_canDeInitAddCombat() )
			{
				if( thePlayer.GetBehaviorGraphInstanceName() == 'SpellsSpearBehavior' )
				{
					OnSpells_canDeInitAddCombat_Spear();
				}
				else
				{
					GotoState( 'Magic_AdditionalCombat_WaitingState' );
				}
			}
			//// spear beh
			if ( thePlayer.IsInCombat() && thePlayer.GetBehaviorGraphInstanceName() == 'Gameplay' && !thePlayer.IsHoldingItemInLHand() && !theGame.IsDialogOrCutscenePlaying() )
			{
				OnActivateSpearBehSpells();
			}
			/*
			else if ( ( !thePlayer.IsInCombat() || thePlayer.IsHoldingItemInLHand() ) 
					&& !thePlayer.IsPerformingFinisher() && !checkForFinisher()	&& thePlayer.GetBehaviorGraphInstanceName() == 'SpellsSpearBehavior' )
			{
				OnDeactivateSpearBehSpells();
			}
			*/
			//// shield spawn
			if ( canSummonShield() )
			{
				if ( !shield_activated )
				{
					OnActivateShieldSpells();
				}
			}
			else
			{
				if ( shield_activated )
				{
					OnDeactivateShieldSpells();
				}
			}
			
			if ( theta_weapon.HasTag('shouldAttachBack') && animType != ATS_SpearThrow )
			{
				shouldAttachBack = false;
			
				theta_weapon.CreateAttachment( thePlayer, 'r_weapon', Vector( 0, 0, 0.4 ) );
				theta_weapon.PlayEffect('appear_blink');
				theta_weapon.SoundEvent("sign_aard_warmup");
				theta_weapon.RemoveTag('shouldAttachBack');
			}
			
			if ( GetCurrentStateName() == 'Magic_AdditionalCombat_Blades' )
			{
				if ( 
					(
					thePlayer.IsDoingSpecialAttack( false ) 
					|| thePlayer.IsDoingSpecialAttack( true ) 
					|| 
					thePlayer.IsPerformingFinisher() 
					|| checkForFinisher()
					|| theGame.IsDialogOrCutscenePlaying() 
					|| thePlayer.IsInNonGameplayCutscene()
					|| thePlayer.IsInGameplayScene()
					|| theGame.IsCurrentlyPlayingNonGameplayScene()
					|| GetWitcherPlayer().IsCastingSign()
					|| thePlayer.IsHoldingItemInLHand()
					|| GetMagicVigil().is_in_manual_aiming
					|| ( GetMagicVigil().GetCurrentStateName() != 'Vigil_Dreaming' && GetMagicVigil().spell_name != 'fireflies' )
					|| thePlayer.IsCrossbowHeld()
					|| thePlayer.IsThrowingItem()
					|| thePlayer.IsThrowingItemWithAim()
					|| thePlayer.IsCurrentlyUsingItemL()
					)
					&& !bladeAttackProcess
					)
				{
					if ( bladesAttachedToHands )
					{
						OnChangeAttachmentBlades( true );
					}
				}
				else
				{
					if ( !bladesAttachedToHands )
					{
						OnChangeAttachmentBlades( false );
					}
				}
			}
		
			checkStanceHack();
		}
	}
	
	var currentWeapon : EPlayerWeapon;
	function checkStanceHack()
	{
		currentWeapon = thePlayer.GetCurrentMeleeWeaponType();
		
		if ( currentWeapon == PW_Steel )
		{
			if ( thePlayer.GetBehaviorVariable( 'playerWeapon' ) != (int)PW_Steel )
			{
				thePlayer.SetBehaviorVariable( 'playerWeapon', (int)PW_Steel );
			}
		}
		else
		if ( currentWeapon == PW_Silver )
		{
			if ( thePlayer.GetBehaviorVariable( 'playerWeapon' ) != (int)PW_Silver )
			{
				thePlayer.SetBehaviorVariable( 'playerWeapon', (int)PW_Silver );
			}
		}
	}
	
	
	function canSummonShield() : bool
	{
		return ( thePlayer.IsInCombat() || animType == ATS_ShieldAttack ) && ( thePlayer.IsGuarded() || animType == ATS_ShieldAttack )
			&& !thePlayer.IsCurrentlyDodging() && !GetWitcherPlayer().IsCastingSign() 
			&& !GetArdatBow().lock_input && !thePlayer.IsDoingSpecialAttack( false ) && !thePlayer.IsDoingSpecialAttack( true )
			&& GetMagicVigil().GetCurrentStateName() == 'Vigil_Dreaming'
			&& ( ( thePlayer.GetBIsInputAllowed() && thePlayer.GetBIsCombatActionAllowed() ) || GetSummonedShield().active )
			&& ( animType == ATS_None || animType == ATS_ShieldAttack )
			;
	}
	function setShieldActive( val : bool )
	{
		shield_activated = val;
	}
	
	
	event OnDestroyed()
	{
	}
	
	event OnActivateShieldSpells(){}
	event OnDeactivateShieldSpells( optional force : bool ){}
	event OnActivateSpearBehSpells(){}
	event OnDeactivateSpearBehSpells(){}
	event OnEventMCombatLightAttack(){}
	event OnEventMCombatLightAttackShield(){}
	event OnEventMCombatHeavyAttack(){}
	event OnEventMCombatLightAttackDtap(){}
	event OnEventMCombatHeavyAttackDtap(){}
	event OnEventMCombatHeavyAttackShield(){}
	event OnAttackInterrupt( optional fromGuard : bool ){}
	event OnAttackInterruptHit(){}
	event OnAttackInterruptFinisher(){}
	event OnActualAttackEnd(){}
	event OnPerformSpecialAnim( sp : ESpellsAnimType ){}
	event OnStartAttackSpells( animEventName : name, animEventType : EAnimationEventType, animInfo : SAnimationEventAnimInfo ){}
	event OnEndAttackSpells( animEventName : name, animEventType : EAnimationEventType, animInfo : SAnimationEventAnimInfo ){}
	event OnSlideToTargetSpells( animEventName : name, animEventType : EAnimationEventType, animInfo : SAnimationEventAnimInfo ){}
	event OnProcessApproachAttackSpells( animEventName : name, animEventType : EAnimationEventType, animInfo : SAnimationEventAnimInfo ){}
	event OnProcessSpellsRescaleAnim( animEventName : name, animEventType : EAnimationEventType, animInfo : SAnimationEventAnimInfo ){}
	event OnAllowBlendSpells( animEventName : name, animEventType : EAnimationEventType, animInfo : SAnimationEventAnimInfo ){}
	event OnEndAttackShield_spells( animEventName : name, animEventType : EAnimationEventType, animInfo : SAnimationEventAnimInfo ){}
	event OnPerformSpecialBladesApproach(){}
	event OnPerformSpecialBladesCombo(){}
	event OnChangeAttachmentBlades( val : bool ){}
	event OnPerformSpecialBladesSweep(){}
	
	
	
	
	function MCombatRegisterAddListeners()
	{
		theInput.RegisterListener( GetMagicVigil(),						'OnCbtDodgeSpells', 					'Dodge' );
		theInput.RegisterListener( GetMagicVigil(),						'OnCbtRollSpells',  					'CbtRoll' );
		//theInput.RegisterListener( GetMagicVigil(),						'OnLockAndGuardSpells', 				'LockAndGuard' );
	}
	function MCombatUnregisterAddListeners()
	{
		theInput.RegisterListener( thePlayer.GetInputHandler(), 		'OnCbtDodge', 							'Dodge' );
		theInput.RegisterListener( thePlayer.GetInputHandler(), 		'OnCbtRoll', 							'CbtRoll' );
		//theInput.RegisterListener( thePlayer.GetInputHandler(), 		'OnCbtLockAndGuard', 					'LockAndGuard' );
	}
	
	function MCombatRegisterListeners()
	{
		theInput.RegisterListener( this,								'OnMCombatLightAttack',  				'AttackLight' );
		theInput.RegisterListener( this,								'OnMCombatHeavyAttack', 				'AttackHeavy' );
																													
		theInput.RegisterListener( this,								'OnMCombatLightAttack2',  				'AttackWithAlternateLight' );
		theInput.RegisterListener( this,								'OnMCombatHeavyAttack2', 				'AttackWithAlternateHeavy' );
		
		FactsAdd("MagicSpellsCOMBATAssumedControls",, 1 );
		//theGame.witcherLog.AddMessage( "MCombatRegisterListeners" );
	}	
	function MCombatUnregisterListeners()	
	{	
		if ( !GetArdatBow().ardat_bow_active && !GetMagicDreamer().active )
		{
			theInput.RegisterListener( thePlayer.GetInputHandler(), 	'OnCbtAttackLight', 					'AttackLight' );
			theInput.RegisterListener( thePlayer.GetInputHandler(), 	'OnCbtAttackHeavy', 					'AttackHeavy' );
																												
			theInput.RegisterListener( thePlayer.GetInputHandler(), 	'OnCbtAttackWithAlternateLight', 		'AttackWithAlternateLight' );
			theInput.RegisterListener( thePlayer.GetInputHandler(), 	'OnCbtAttackWithAlternateHeavy', 		'AttackWithAlternateHeavy' );
		}
		else if ( GetArdatBow().ardat_bow_active )
		{
			GetArdatBow().Register_Ardat_Keys_MainState();
		}
		else if ( GetMagicDreamer().active )
		{
			register_swordless_input_spells();
		}
		
		FactsAdd("MagicSpellsCOMBATLeftControls",, 1 );
		//theGame.witcherLog.AddMessage( "MCombatUnregisterListeners" );
	}	

	event OnManualAimKeyPressedAndReleased()
	{
		var forward, side 		: float;
		var special				: ESpellsAnimType;
		var has_stam			: bool;
		var staminaCost			: float;
		
		has_stam = true;
		
		forward	= theInput.GetActionValue('GI_AxisLeftY');
		side	= theInput.GetActionValue('GI_AxisLeftX');
		
		if ( GetCurrentStateName() == 'Magic_AdditionalCombat_Blades' )
		{
			if ( theInput.IsActionPressed('LockAndGuard') )
			{
				staminaCostSp = 10;
				if ( spells_has_enough_stamina_custom ( staminaCostSp ) )
				{
					OnPerformSpecialBladesSweep();
				}
				else
				{
					thePlayer.SoundEvent("gui_no_stamina");
				}
			}
			else
			if ( forward < -0.25 )
			{
				staminaCostSp = 10;
				if ( spells_has_enough_stamina_custom ( staminaCostSp ) )
				{
					OnPerformSpecialBladesApproach();
				}
				else
				{
					thePlayer.SoundEvent("gui_no_stamina");
				}
			}
			else
			if ( forward > 0.25 )
			{
				staminaCostSp = AddCSpellsGetStaminaCost()*0.3;
				if ( spells_has_enough_stamina_custom ( staminaCostSp ) )
				{
					OnPerformSpecialBladesCombo();
				}
				else
				{
					thePlayer.SoundEvent("gui_no_stamina");
				}
			}
		}
		else
		if ( GetCurrentStateName() == 'Magic_AdditionalCombat_Spear' )
		{
			if ( theInput.IsActionPressed('LockAndGuard') )
			{
				special = ATS_ShieldAttack;
				staminaCostSp = 10;
			}
			else
			if ( forward < -0.25 /*&& AbsF( side ) < 0.25*/ )
			{
				special = ATS_SpearThrow;
				staminaCostSp = 30;
			}
			else
			if ( forward > 0.25 /*&& AbsF( side ) < 0.25*/ )
			{
				special =  ATS_Combo;
				staminaCostSp = AddCSpellsGetStaminaCost()*0.3;
			}
			
			
			if ( !spells_has_enough_stamina_custom ( staminaCostSp ) )
			{
				has_stam = false;
				thePlayer.SoundEvent("gui_no_stamina");
			}
			
			if ( canPerformAttack && canAttackInternal() && animType != ATS_HeavySlash && animType != ATS_Thrust && has_stam )
			{
				OnPerformSpecialAnim( special );
			}
			else if ( has_stam )
			{
				bufferedAction = special;
			}
		}
	}
	
	event OnMCombatLightAttack( action : SInputAction )
	{
		if ( IsPressed(action) )
		{
			if ( thePlayer.IsHoldingItemInLHand() ) 
			{
				thePlayer.SetupCombatAction( EBAT_LightAttack, BS_Pressed );
				return false;
			}
			
			if ( finisherInProgress || thePlayer.IsPerformingFinisher() )
			{
				//theGame.witcherLog.AddMessage("<font size=\"40\">" + "IsPerformingFinisher" + "</font>"  );
				return false;
			}
		
			if ( checkForFinisher() )
			{
				finisherInProgress = true;
			
				OnAttackInterruptFinisher();
				thePlayer.GetRootAnimatedComponent().PlaySlotAnimationAsync( '', 'PLAYER_SLOT' );
				
				if ( actorTarget.HasBuff( EET_HeavyKnockdown )  || actorTarget.HasBuff( EET_Knockdown ) || actorTarget.HasBuff( EET_Ragdoll ) )
				{
					thePlayer.SetupCombatAction( EBAT_LightAttack, BS_Pressed );
				}
				else
				{
					thePlayer.AddTimer( 'PerformFinisher', 0.0 );
				}
				
				return false;
			}
		
			if( pressTimeL + doubleTap_window >= theGame.GetEngineTimeAsSeconds() )
			{
				doubleTap = true;
			}
			else
			{
				doubleTap = false;
			}
			
			if ( doubleTap ) 
			{
				SPButton_LightAttack_DoubleTap();
			}
			else
			{
				SPButton_LightAttack();
			}
			
			pressTimeL = theGame.GetEngineTimeAsSeconds();
		}
	}
	event OnMCombatLightAttack2( action : SInputAction )
	{
		var switchAttack : bool;
		
		switchAttack = ShouldSwitchAttack_spells_combat();
		
		if ( IsPressed(action) )
		{
			if ( thePlayer.IsHoldingItemInLHand() ) 
			{
				thePlayer.SetupCombatAction( EBAT_LightAttack, BS_Pressed );
				return false;
			}
			
			if ( finisherInProgress || thePlayer.IsPerformingFinisher() )
			{
				//theGame.witcherLog.AddMessage("<font size=\"40\">" + "IsPerformingFinisher" + "</font>"  );
				return false;
			}
			
			//theGame.witcherLog.AddMessage("<font size=\"40\">" + "continue" + "</font>"  );
			
			if ( checkForFinisher() )
			{
				finisherInProgress = true;
			
				OnAttackInterruptFinisher();
				thePlayer.GetRootAnimatedComponent().PlaySlotAnimationAsync( '', 'PLAYER_SLOT' );
				
				if ( actorTarget.HasBuff( EET_HeavyKnockdown )  || actorTarget.HasBuff( EET_Knockdown ) || actorTarget.HasBuff( EET_Ragdoll ) )
				{
					thePlayer.SetupCombatAction( EBAT_LightAttack, BS_Pressed );
				}
				else
				{
					thePlayer.AddTimer( 'PerformFinisher', 0.0 );
				}
				
				return false;
			}
		
			if ( switchAttack )
			{
				if( pressTimeH + doubleTap_window >= theGame.GetEngineTimeAsSeconds() )
				{
					doubleTap = true;
				}
				else
				{
					doubleTap = false;
				}
			
				if ( doubleTap ) 
				{
					SPButton_HeavyAttack_DoubleTap();
				}
				else
				{
					SPButton_HeavyAttack();
				}
				
				pressTimeH = theGame.GetEngineTimeAsSeconds();
			}
			else
			{
				if( pressTimeL + doubleTap_window >= theGame.GetEngineTimeAsSeconds() )
				{
					doubleTap = true;
				}
				else
				{
					doubleTap = false;
				}
			
				if ( doubleTap ) 
				{
					SPButton_LightAttack_DoubleTap();
				}
				else
				{
					SPButton_LightAttack();
				}
				
				pressTimeL = theGame.GetEngineTimeAsSeconds();
			}
		}
	}
	event OnMCombatHeavyAttack( action : SInputAction )
	{
		if ( IsPressed(action) )
		{
			if ( thePlayer.IsHoldingItemInLHand() ) 
			{
				thePlayer.SetupCombatAction( EBAT_HeavyAttack, BS_Released );
				return false;
			}
			
			if ( finisherInProgress || thePlayer.IsPerformingFinisher() )
			{
				//theGame.witcherLog.AddMessage("<font size=\"40\">" + "IsPerformingFinisher" + "</font>"  );
				return false;
			}
		
			if ( checkForFinisher() )
			{
				finisherInProgress = true;
			
				OnAttackInterruptFinisher();
				thePlayer.GetRootAnimatedComponent().PlaySlotAnimationAsync( '', 'PLAYER_SLOT' );
				
				if ( actorTarget.HasBuff( EET_HeavyKnockdown )  || actorTarget.HasBuff( EET_Knockdown ) || actorTarget.HasBuff( EET_Ragdoll ) )
				{
					thePlayer.SetupCombatAction( EBAT_HeavyAttack, BS_Released );
				}
				else
				{
					thePlayer.AddTimer( 'PerformFinisher', 0.0 );
				}
				
				return false;
			}
		
			if( pressTimeH + doubleTap_window >= theGame.GetEngineTimeAsSeconds() )
			{
				doubleTap = true;
			}
			else
			{
				doubleTap = false;
			}
			
			if ( doubleTap ) 
			{
				SPButton_HeavyAttack_DoubleTap();
			}
			else
			{
				SPButton_HeavyAttack();
			}
			
			pressTimeH = theGame.GetEngineTimeAsSeconds();
		}
	}
	event OnMCombatHeavyAttack2( action : SInputAction )
	{
		if ( IsPressed(action) )
		{
			if ( thePlayer.IsHoldingItemInLHand() ) 
			{
				thePlayer.SetupCombatAction( EBAT_HeavyAttack, BS_Released );
				return false;
			}
			
			if ( finisherInProgress || thePlayer.IsPerformingFinisher() )
			{
				//theGame.witcherLog.AddMessage("<font size=\"40\">" + "IsPerformingFinisher" + "</font>"  );
				return false;
			}
		
			if ( checkForFinisher() )
			{
				finisherInProgress = true;
			
				OnAttackInterruptFinisher();
				thePlayer.GetRootAnimatedComponent().PlaySlotAnimationAsync( '', 'PLAYER_SLOT' );
				
				if ( actorTarget.HasBuff( EET_HeavyKnockdown )  || actorTarget.HasBuff( EET_Knockdown ) || actorTarget.HasBuff( EET_Ragdoll ) )
				{
					thePlayer.SetupCombatAction( EBAT_HeavyAttack, BS_Released );
				}
				else
				{
					thePlayer.AddTimer( 'PerformFinisher', 0.0 );
				}
				
				return false;
			}
		
			if( pressTimeH + doubleTap_window >= theGame.GetEngineTimeAsSeconds() )
			{
				doubleTap = true;
			}
			else
			{
				doubleTap = false;
			}
			
			if ( doubleTap ) 
			{
				SPButton_HeavyAttack_DoubleTap();
			}
			else
			{
				SPButton_HeavyAttack();
			}
			
			pressTimeH = theGame.GetEngineTimeAsSeconds();
		}
	}

	function ShouldSwitchAttack_spells_combat():bool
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
	
	////////// BUTTONS
	function SPButton_LightAttack()	
	{
		if ( GetCurrentStateName() == 'Magic_AdditionalCombat_Blades' )
		{
			if ( !bladeAttack && animType != ATS_LeftHandAttack && animType != ATS_RightHandAttack )
			{
				queuedbutton = 'None';
				OnEventMCombatLightAttack();
			}
			else
			{
				queuedbutton = 'la';
			}
		}
		else
		if ( GetCurrentStateName() == 'Magic_AdditionalCombat_Spear' )
		{
			if ( canPerformAttack && animType != ATS_HeavySlash && animType != ATS_Thrust )
			{
				OnEventMCombatLightAttack();
			}
			else
			{
				bufferedAction = ATS_Thrust;
			}
		}
	}
	
	function SPButton_LightAttack_DoubleTap()	
	{
		if ( GetCurrentStateName() == 'Magic_AdditionalCombat_Blades' )
		{
			if ( !bladeAttack )
			{
				queuedbutton = 'None';
				OnEventMCombatLightAttackDtap();
			}
			else
			{
				queuedbutton = 'laDTC';
			}
		}
		else
		if ( GetCurrentStateName() == 'Magic_AdditionalCombat_Spear' )
		{
			if ( canPerformAttack )
			{
				OnEventMCombatLightAttackDtap();
			}
			else
			{
				bufferedAction = ATS_Far;
			}
		}
	}
	
	
	function SPButton_HeavyAttack()	
	{
		if ( GetCurrentStateName() == 'Magic_AdditionalCombat_Blades' )
		{
			if ( !bladeAttack && animType != ATS_LeftHandAttack && animType != ATS_RightHandAttack )
			{
				queuedbutton = 'None';
				OnEventMCombatHeavyAttack();
			}
			else
			{
				queuedbutton = 'ha';
			}
		}
		else
		if ( GetCurrentStateName() == 'Magic_AdditionalCombat_Spear' )
		{
			if ( canPerformAttack && animType != ATS_HeavySlash && animType != ATS_Thrust )
			{
				OnEventMCombatHeavyAttack();
			}
			else
			{
				bufferedAction = ATS_HeavySlash;
			}
		}
	}
	
	function SPButton_HeavyAttack_DoubleTap()	
	{
		if ( GetCurrentStateName() == 'Magic_AdditionalCombat_Blades' )
		{
			if ( !bladeAttack || animType == ATS_ShortCombo )
			{
				queuedbutton = 'None';
				OnEventMCombatHeavyAttackDtap();
			}
			else
			{
				queuedbutton = 'haDT';
			}
		}
		else
		if ( GetCurrentStateName() == 'Magic_AdditionalCombat_Spear' )
		{
			if ( !spells_has_enough_stamina_custom ( AddCSpellsGetStaminaCost( true ) ) )
			{
				thePlayer.SoundEvent("gui_no_stamina");
				if ( bufferedAction == ATS_HeavySlash )
				{
					bufferedAction = ATS_None;
				}
			}
			else
			if ( canPerformAttack  )
			{
				OnEventMCombatHeavyAttackDtap();
			}
			else
			{
				bufferedAction = ATS_Special;
			}
		}
	}
	////////// BUTTONS
	
	
	function getActorTarget( optional finisher : bool )
	{
		var tmpActorTarget : CActor;
	
		actorTarget = NULL;
		
		/*
		if ( (CActor)thePlayer.GetDisplayTarget() && thePlayer.IsDisplayTargetTargetable() )
		{
			actorTarget = (CActor)thePlayer.GetDisplayTarget();	
		}
		else if ( (CActor)thePlayer.GetTarget() )
		{
			actorTarget = (CActor)thePlayer.GetTarget();
		}
		else if( !actorTarget && thePlayer.IsCombatMusicEnabled() )
		{
			actorTarget = thePlayer.moveTarget;	
		}
		*/
		
		tmpActorTarget = ((CActor) thePlayer.GetCombatActionTarget( EBAT_LightAttack ));
		
		if ( spells_checkAttitude( tmpActorTarget ) )
		{
			actorTarget = tmpActorTarget;
		}
		
		if ( !actorTarget && !finisher )
		{
			if ( (CActor)thePlayer.GetDisplayTarget() && thePlayer.IsDisplayTargetTargetable() )
			{
				tmpActorTarget = (CActor)thePlayer.GetDisplayTarget();	
			}
			else if ( (CActor)thePlayer.GetTarget() )
			{
				tmpActorTarget = (CActor)thePlayer.GetTarget();
			}
			else if( !tmpActorTarget && thePlayer.IsCombatMusicEnabled() )
			{
				tmpActorTarget = thePlayer.moveTarget;	
			}
			
			if ( spells_checkAttitude( tmpActorTarget ) )
			{
				actorTarget = tmpActorTarget;
			}
		}
	}
	
	function checkForFinisher() : bool
	{
		var shouldPerformFinisher 	: bool;
		var npc						: CNewNPC;
		var comp					: CComponent;
		var compEnabled				: bool;
		
		shouldPerformFinisher = false;
		
		getActorTarget( true );
	
		npc = (CNewNPC)actorTarget;
	
		if(npc)
		{
			comp = npc.GetComponent("Finish");
			compEnabled = comp.IsEnabled();
		}
		
		if ( compEnabled && VecDistance( thePlayer.GetWorldPosition(), npc.GetNearestPointInBothPersonalSpaces( thePlayer.GetWorldPosition() ) ) < 1.5f )
		{
			shouldPerformFinisher = true;
			
			//npc.SignalGameplayEvent( 'Finisher' );
		}
		else
		{
			shouldPerformFinisher = false;
		}
		
		return shouldPerformFinisher;
	}
	
	timer function playBlinkHit( deltaTime : float , id : int)
	{
		theta_weapon.PlayEffect('appear_blink_hit');
	}
	timer function playBlinkHitAdd( deltaTime : float , id : int)
	{
		theta_weapon.PlayEffect('appear_blink_hit_add');
	}
	timer function playBlinkHitAdd2( deltaTime : float , id : int)
	{
		theta_weapon.PlayEffect('appear_blink_hit_add2');
	}
	timer function playBlinkHitAdd3( deltaTime : float , id : int)
	{
		theta_weapon.PlayEffect('beam_blink');
	}
	timer function playShieldHit( deltaTime : float , id : int)
	{
		GetSummonedShield().PlayEffect('deflect_projectile');
	}
	timer function playBlinkHitBlades( deltaTime : float , id : int)
	{
		r_blade.PlayEffect('appear_blink_hit');
		l_blade.PlayEffect('appear_blink_hit');
		
		r_bladeA.PlayEffect('appear_blink_hit');
		l_bladeA.PlayEffect('appear_blink_hit');
	}
	
	
	timer function rotation_sliding_function( deltaTime : float , id : int)
	{
		var movementAdjustor 														: CMovementAdjustor;
		var ticket_spell	 														: SMovementAdjustmentRequestTicket;	
		
		movementAdjustor = thePlayer.GetMovingAgentComponent().GetMovementAdjustor();
		ticket_spell = movementAdjustor.CreateNewRequest( 'Spells_rotation_addCombat');
		movementAdjustor.MaxRotationAdjustmentSpeed( ticket_spell, 500 );
		movementAdjustor.MaxLocationAdjustmentSpeed( ticket_spell, slidingSpeed );
		if ( towardsTarget && actorTarget && actorTarget.IsAlive() )
		{
			movementAdjustor.RotateTowards( ticket_spell, actorTarget, offsetHeading );
			if ( slidingTo )
			{
				movementAdjustor.SlideTowards( ticket_spell, actorTarget, minSlideDistance, minSlideDistance );
			}
		}
		else
		{
			movementAdjustor.RotateTo( ticket_spell, VecHeading( theCamera.GetCameraDirection() ) + offsetHeading );
			if ( slidingTo )
			{
				movementAdjustor.SlideTo( ticket_spell, thePlayer.GetWorldPosition() + thePlayer.GetWorldForward()*2 );
			}
		}
	}
	
	timer function failsafe_cancel( deltaTime : float , id : int)
	{
		//theGame.witcherLog.AddMessage("<font size=\"40\">" + "failsafe_cancel" + "</font>"  );
		OnAttackInterrupt();
	}
	
	function setSpeed( val : float )
	{
		resetSpeed();
		if ( speedID == -1 )
		{
			speedID = thePlayer.SetAnimationSpeedMultiplier( val );
		}
	}
	function resetSpeed()
	{
		if ( speedID != -1 )
		{
			//theGame.witcherLog.AddMessage("<font size=\"40\">" + "SPEED = " + thePlayer.GetAnimationTimeMultiplier() + "</font>"  );
			thePlayer.ResetAnimationSpeedMultiplier( speedID );
			speedID = -1;
		}
	}
	
	function specialAttackInput() : bool
	{
		var res : bool;
	
		res = false;
		
		if ( theInput.IsActionPressed('SpecialAttackWithAlternateLight') || theInput.IsActionPressed('SpecialAttackLight') )
		{
			if ( thePlayer.IsActionAllowed(EIAB_LightAttacks) && thePlayer.IsActionAllowed(EIAB_SpecialAttackLight) && thePlayer.CanUseSkill(S_Sword_s01) )
			{
				res = true;
				vanillaLspecial = true;
			}
		}
		if ( theInput.IsActionPressed('SpecialAttackWithAlternateHeavy') || theInput.IsActionPressed('SpecialAttackHeavy') )
		{
			if ( thePlayer.IsActionAllowed(EIAB_HeavyAttacks) && thePlayer.IsActionAllowed(EIAB_SpecialAttackHeavy) && thePlayer.CanUseSkill(S_Sword_s02) )
			{
				res = true;
				vanillaHspecial = true;
			}
		}
		
		return res;
	}
	
	function canAttackInternal( optional animT : ESpellsAnimType, optional staminaCost : float ) : bool
	{
		var hasStamina 	: bool;
		var showInd		: bool;
		
		hasStamina 	= true;
		showInd		= false;
		
		if ( 		
				animT 		== ATS_HeavySlash 
			) 
			{ 	hasStamina 	= thePlayer.HasStaminaToUseAction(ESAT_LightAttack); showInd = true; }
				
		if ( 		
				animT 		== ATS_Thrust 
			|| 	animT 		== ATS_Far 
			) 
			{ 	hasStamina 	= thePlayer.HasStaminaToUseAction(ESAT_HeavyAttack); showInd = true; }
			
		if ( 		
				animT 		== ATS_RightHandAttack 
			|| 	animT 		== ATS_LeftHandAttack	
			) 
			{ 	hasStamina 	= thePlayer.HasStaminaToUseAction(ESAT_LightAttack, , , 0.5 ); showInd = true; }
				
		if ( 		
				animT 		== ATS_HeavyRHandAttack	
			) 
			{ 	hasStamina 	= thePlayer.HasStaminaToUseAction(ESAT_HeavyAttack, , , 0.5 ); showInd = true; }
			
		if ( thePlayer.GetStat(BCS_Stamina) < staminaCost )	{ hasStamina = false; showInd = true; }
		
		if ( !hasStamina && showInd )
		{
			thePlayer.SoundEvent("gui_no_stamina");
		}
	
		return 	!GetWitcherPlayer().IsCastingSign()
				&& ( ( thePlayer.GetBIsInputAllowed() || thePlayer.GetBIsCombatActionAllowed() ) 
					|| thePlayer.IsGuarded() /*|| ( thePlayer.isInParryOrCounter && GetCurrentStateName() == 'Magic_AdditionalCombat_Blades' )*/ )
				&& ( !thePlayer.IsCurrentlyDodging() || thePlayer.GetBIsInputAllowed() || thePlayer.GetBIsCombatActionAllowed() )
				&& !thePlayer.IsPerformingFinisher()
				&& !GetArdatBow().lock_input
				
				&& !GetMagicVigil().internalRestriction
				
				&& hasStamina
				;
	}
	
	function setCustomAngle( val : float )
	{
		curAttAngle = val;
	}
	
	function AddCSpellsGetStaminaCost( optional cast : bool ) : float
	{
		var mult : float;
	
		mult = 1;
		if ( cast ) { mult = 0.9; }
	
		return Spells_overall_stamina_cost() * mult;
	}
	
	timer function restore_player_weapon( deltaTime : float , id : int)
	{
		theta_weapon.Teleport( thePlayer.GetWorldPosition() + Vector( 0, 0, -10) );
		theta_weapon.DestroyAfter( 0.6 );
	}
	
	function createShield( ice : bool )
	{
		shield_activated = false;
		GetSummonedShield().Destroy();
		if ( !ice )
		{
			shield = (SpellsSummonedShield)theGame.CreateEntity( getQSSpawner().AddCombat.shield_add_spells, thePlayer.GetWorldPosition() + Vector( 0, 0, -10 ) );
		}
		else
		{
			shield = (SpellsSummonedShield)theGame.CreateEntity( getQSSpawner().AddCombat.shield_add_spells_ice, thePlayer.GetWorldPosition() + Vector( 0, 0, -10 ) );
		}
	}
}

struct SpellsAttackAnims
{
	var aName 			: name;
	var speed 			: float;
	var angle			: float;
	var waitTime		: float;
};
state Magic_AdditionalCombat_Spear in W3MagicCombat
{
	var slideTicket 							: SMovementAdjustmentRequestTicket;
	var movementAdjustor						: CMovementAdjustor;
	var actionBlockingExceptions 			: array<EInputActionBlock>;
	var aSlash, aThrust, aFar, aShield		: array<SpellsAttackAnims>;
	var tempArr								: SpellsAttackAnims;
	var attackAnim								: name;
	var sett 									: SAnimatedComponentSlotAnimationSettings;
	var i 										: int;
	var animSpeed								: float;
	var timeAfterAttack						: float;
	var sleepTime								: float;
	var blend									: float;
	var blendOut								: float;
	var rigOffsetX								: float;
	var rigOffsetY								: float;
	var rigOffsetZ								: float;
	var spearThrowing							: bool;
	var spearThrow 							: SpellsSpearThrow;
	
	var stickMesh, tipMesh					: CComponent;
	var bladeMesh1, bladeMesh2				: CComponent;
	var timeInit								: float;

	event OnEnterState( prevStateName : name )
	{
		var euler_attach_spear		: EulerAngles;
		var vector_attach_spear		: Vector;
	
		FactsAdd("vigil_addCombat_blades_activated",,1);
	
		actionBlockingExceptions.PushBack( EIAB_Movement 				);
		actionBlockingExceptions.PushBack( EIAB_RunAndSprint 			);
	  //actionBlockingExceptions.PushBack( EIAB_Roll 					);		
	  //actionBlockingExceptions.PushBack( EIAB_Dodge 					);
		actionBlockingExceptions.PushBack( EIAB_Climb 					);
		actionBlockingExceptions.PushBack( EIAB_Slide 					);
		actionBlockingExceptions.PushBack( EIAB_Sprint		 			);
		
		actionBlockingExceptions.PushBack( EIAB_SwordAttack, 			);
		actionBlockingExceptions.PushBack( EIAB_LightAttacks, 			);
		actionBlockingExceptions.PushBack( EIAB_HeavyAttacks, 			);
		actionBlockingExceptions.PushBack( EIAB_SpecialAttackLight, 	);
		actionBlockingExceptions.PushBack( EIAB_SpecialAttackHeavy, 	);
		
		actionBlockingExceptions.PushBack( EIAB_Interactions, 			);
		actionBlockingExceptions.PushBack( EIAB_InteractionAction, 		);
		
		
		///
		/*
		thePlayer.BlockAction( EIAB_Interactions, 			'MagicSpellsAddCombatExtra' );
		thePlayer.BlockAction( EIAB_FastTravel, 			'MagicSpellsAddCombatExtra' );
		thePlayer.BlockAction( EIAB_FastTravelGlobal, 		'MagicSpellsAddCombatExtra' );
		thePlayer.BlockAction( EIAB_MountVehicle, 			'MagicSpellsAddCombatExtra' );
		thePlayer.BlockAction( EIAB_OpenMeditation, 		'MagicSpellsAddCombatExtra' );
		thePlayer.BlockAction( EIAB_MeditationWaiting, 		'MagicSpellsAddCombatExtra' );
		thePlayer.BlockAction( EIAB_OpenMeditation, 		'MagicSpellsAddCombatExtra' );
		*/
		///
		
		parent.canPerformAttack = true;
		parent.active = true;
		spearThrowing = false;
		parent.MCombatRegisterListeners();
		
		fill_slashAttackAnims();
		fill_thrustAttackAnims();
		fill_farAttackAnims();
		fill_shieldAttackAnims();
		
		if ( SPGetIceBlade_1() )		// debug spells
		{
			parent.createShield( true );
		}
		else
		{
			parent.createShield( false );
		}
		
		euler_attach_spear.Roll 	= -2;
		euler_attach_spear.Pitch = -1;
		euler_attach_spear.Yaw 	= 0;
		
		vector_attach_spear.X 	= -0.02;
		vector_attach_spear.Y 	= 0.02;
		vector_attach_spear.Z 	= 0.4;
		
		parent.theta_weapon = (CEntity)theGame.CreateEntity( getQSSpawner().AddCombat.theta_weapon, thePlayer.GetWorldPosition() );
		parent.theta_weapon.CreateAttachment( thePlayer, 'r_weapon', vector_attach_spear, euler_attach_spear );
		parent.theta_weapon.PlayEffect('appear_blink');
		
		timeInit = EngineTimeToFloat( theGame.GetEngineTime() );
		parent.AddTimer( 'hideMeshes', 0.001, true );
		
		thePlayer.GetInventory().GetItemEntityUnsafe(thePlayer.GetInventory().GetItemFromSlot('r_weapon')).SetHideInGame( true );
	}
	timer function hideMeshes( deltaTime : float , id : int)
	{
		stickMesh = parent.theta_weapon.GetComponent('stick');
		tipMesh = parent.theta_weapon.GetComponent('tip');
		bladeMesh1 = parent.theta_weapon.GetComponent('blade1');
		bladeMesh2 = parent.theta_weapon.GetComponent('blade2');
		if( stickMesh && tipMesh && bladeMesh1 && bladeMesh2 )
		{
			if ( SPGetIceBlade_1() )
			{
				tipMesh.SetScale( Vector( 0, 0, 0 ) );
				bladeMesh2.SetScale( Vector( 1.5, 2, 1 ) );
			}
			else
			{
				bladeMesh2.SetScale( Vector( 0, 0, 0 ) );
			}
		
			bladeMesh1.SetScale( Vector( 0, 0, 0 ) );
			parent.RemoveTimer('hideMeshes');
			//theGame.witcherLog.AddMessage("rescaled" + ":  " + ( EngineTimeToFloat( theGame.GetEngineTime() ) - timeInit ) );
		}
	}
	
	
	event OnActivateSpearBehSpells()
	{
		if ( parent.animType == ATS_None )
		{
			parent.beh_activated = true;
			act_beh_add_combat();
		}
	}
	entry function act_beh_add_combat()
	{
		var animsett						: SAnimatedComponentSlotAnimationSettings;
		var stupidArray : array< name >;
		
		parent.LockEntryFunction(true);
		
		animsett.blendIn = 1;
		animsett.blendOut = 1;
		thePlayer.GetRootAnimatedComponent().PlaySlotAnimationAsync( 'locomotion_idle', 'PLAYER_SLOT', animsett );
		
		animsett.blendIn = 1;
		thePlayer.GetRootAnimatedComponent().PlaySlotAnimationAsync( 'locomotion_idle', 'PLAYER_SLOT', animsett );

		Sleep( 0.05 / thePlayer.GetAnimationTimeMultiplier() );
		
		stupidArray.Clear();
		stupidArray.PushBack( 'SpellsSpearBehavior' );
		thePlayer.ActivateAndSyncBehaviors( stupidArray );
		
		thePlayer.GotoState( 'Combat' );
		thePlayer.SetPlayerCombatStance( PCS_AlertNear, true );
		
		parent.LockEntryFunction(false);
	}
	event OnDeactivateSpearBehSpells()
	{
		if ( parent.animType == ATS_None )
		{
			parent.beh_activated = false;
			deact_beh_add_combat();
		}
	}
	entry function deact_beh_add_combat()
	{
		var stupidArray : array< name >;
	
		parent.LockEntryFunction(true);
		stupidArray.Clear();
		stupidArray.PushBack( 'Gameplay' );
		thePlayer.ActivateAndSyncBehaviors( stupidArray );
		parent.LockEntryFunction(false);
	}
	
	event OnActivateShieldSpells()
	{
		GetSummonedShield().OnAttachSummonedShield();
	}
	event OnDeactivateShieldSpells( optional force : bool )
	{
		GetSummonedShield().OnDeattachSummonedShield( force );
	}
	
	function fill_slashAttackAnims()
	{
		aSlash.Clear();
			tempArr.aName = 'man_npc_2hhalberd_attack_03_rp_spells'; 				tempArr.speed = 1.2;	tempArr.angle = 200;	tempArr.waitTime = 0.57;
				aSlash.PushBack( tempArr );		
			tempArr.aName = 'man_npc_2hhalberd_attack_04_rp_spells'; 				tempArr.speed = 1.3;	tempArr.angle = 270;	tempArr.waitTime = 0.65;
				aSlash.PushBack( tempArr );	
				
			tempArr.aName = 'man_mage_melee_attack_01_addCSpells'; 					tempArr.speed = 1.0;	tempArr.angle = 100;    tempArr.waitTime = 0.25;
				aSlash.PushBack( tempArr );
			tempArr.aName = 'man_mage_melee_attack_02_addCSpells'; 					tempArr.speed = 1.0;	tempArr.angle = 120;    tempArr.waitTime = 0.20;
				aSlash.PushBack( tempArr );
		
			tempArr.aName = 'man_npc_mace_1hand_attack_h_02_lp_spells'; 			tempArr.speed = 1.4;	tempArr.angle = 360;	tempArr.waitTime = 0.65;
				aSlash.PushBack( tempArr );
		
			tempArr.aName = 'man_npc_2hhammer_attack_02_lp_spells'; 				tempArr.speed = 1.6;	tempArr.angle = 360;	tempArr.waitTime = 0.80;
				aSlash.PushBack( tempArr );
			tempArr.aName = 'man_npc_2hhammer_attack_02_rp_spells'; 				tempArr.speed = 1.6;	tempArr.angle = 360;	tempArr.waitTime = 1.10;
				aSlash.PushBack( tempArr );
			tempArr.aName = 'man_npc_2hhammer_attack_03_rp_spells'; 				tempArr.speed = 1.3;	tempArr.angle = 360;	tempArr.waitTime = 0.90;
				aSlash.PushBack( tempArr );
		
			tempArr.aName = 'man_npc_2haxe_attack_01_lp_spells'; 					tempArr.speed = 1.5;	tempArr.angle = 120;	tempArr.waitTime = 1.10;
				aSlash.PushBack( tempArr );	
			tempArr.aName = 'man_npc_2haxe_attack_02_lp_spells'; 					tempArr.speed = 1.3;	tempArr.angle = 270;	tempArr.waitTime = 1.10;
				aSlash.PushBack( tempArr );	
			tempArr.aName = 'man_npc_2haxe_attack_03_lp_spells'; 					tempArr.speed = 1.3;	tempArr.angle = 120;	tempArr.waitTime = 1.10;
				aSlash.PushBack( tempArr );		
			tempArr.aName = 'man_npc_2haxe_attack_03_rp_spells'; 					tempArr.speed = 1.3;	tempArr.angle = 270;	tempArr.waitTime = 1.10;
				aSlash.PushBack( tempArr );	
			tempArr.aName = 'man_npc_2haxe_attack_01_rp_spells'; 					tempArr.speed = 1.3;	tempArr.angle = 300;	tempArr.waitTime = 1.10;
				aSlash.PushBack( tempArr );	
			
			tempArr.aName = 'man_npc_sword_2hand_attack_h_1_spells'; 				tempArr.speed = 1;		tempArr.angle = 300;	tempArr.waitTime = 0.80;
				aSlash.PushBack( tempArr );	
			tempArr.aName = 'man_npc_sword_2hand_attack_h_2_spells'; 				tempArr.speed = 1;		tempArr.angle = 330;	tempArr.waitTime = 0.80;
				aSlash.PushBack( tempArr );	
			tempArr.aName = 'man_npc_sword_2hand_attack_l_2_spells'; 				tempArr.speed = 0.9;	tempArr.angle = 330;	tempArr.waitTime = 0.80;
				aSlash.PushBack( tempArr );	
			
				
				
			//tempArr.aName = 'man_npc_mace_1hand_attack_l_01_lp_spells'; 			tempArr.speed = 1.1;	tempArr.angle = 40;
			//	aSlash.PushBack( tempArr );			
			//tempArr.aName = 'man_npc_mace_1hand_attack_l_01_rp_spells'; 			tempArr.speed = 1.1;	tempArr.angle = 40;
			//	aSlash.PushBack( tempArr );			
			//tempArr.aName = 'man_npc_mace_1hand_attack_l_03_lp_spells'; 			tempArr.speed = 1.0;	tempArr.angle = 100;
			//	aSlash.PushBack( tempArr );			
			//tempArr.aName = 'man_npc_mace_1hand_attack_l_04_rp_spells'; 			tempArr.speed = 1.0;	tempArr.angle = 100;
			//	aSlash.PushBack( tempArr );
			//tempArr.aName = 'man_npc_mace_1hand_attack_h_02_rp_spells'; 			tempArr.speed = 1.5;	tempArr.angle = 360;		//1.3
			//	aSlash.PushBack( tempArr );
	}
	function fill_thrustAttackAnims()
	{
		aThrust.Clear();
		
			tempArr.aName = 'man_npc_2hhammer_attack_01_lp_spells'; 				tempArr.speed = 1.5;	tempArr.angle = 30;		tempArr.waitTime = 0.50;
				aThrust.PushBack( tempArr );
			tempArr.aName = 'man_npc_2hhammer_attack_01_rp_spells'; 				tempArr.speed = 1.7;	tempArr.angle = 30;		tempArr.waitTime = 0.60;
				aThrust.PushBack( tempArr );
			
			tempArr.aName = 'man_npc_2hhalberd_attack_01_rp_spells'; 				tempArr.speed = 1.4;	tempArr.angle = 30;		tempArr.waitTime = 0.70;
				aThrust.PushBack( tempArr );		
			tempArr.aName = 'man_npc_2hhalberd_attack_02_rp_spells'; 				tempArr.speed = 1.4;	tempArr.angle = 30;		tempArr.waitTime = 0.80;
				aThrust.PushBack( tempArr );	
			tempArr.aName = 'man_npc_2hhalberd_attack_special_01_rp_spells'; 		tempArr.speed = 1.2;	tempArr.angle = 30;		tempArr.waitTime = 0.70;
				aThrust.PushBack( tempArr );
			
			tempArr.aName = 'man_npc_2hspear_attack_01_rp_spells'; 					tempArr.speed = 0.9;	tempArr.angle = 30;		tempArr.waitTime = 0.50;
				aThrust.PushBack( tempArr );		
			tempArr.aName = 'man_npc_2hspear_attack_02_rp_spells'; 					tempArr.speed = 1.1;	tempArr.angle = 30;		tempArr.waitTime = 0.50;
				aThrust.PushBack( tempArr );		
			tempArr.aName = 'man_npc_2hspear_attack_03_rp_spells'; 					tempArr.speed = 1.0;	tempArr.angle = 30;		tempArr.waitTime = 0.50;
				aThrust.PushBack( tempArr );		
			tempArr.aName = 'man_npc_2hspear_attack_04_rp_spells'; 					tempArr.speed = 1.0;	tempArr.angle = 30;		tempArr.waitTime = 0.50;
				aThrust.PushBack( tempArr );
			tempArr.aName = 'man_npc_2hspear_attack_special_02_rp_spells'; 			tempArr.speed = 1.2;	tempArr.angle = 30;		tempArr.waitTime = 0.80;
				aThrust.PushBack( tempArr );	
			
			
		//	tempArr.aName = 'man_npc_2hhammer_attack_03_lp_spells'; 				tempArr.speed = 1.5;	tempArr.angle = 30;		???	
		//		aThrust.PushBack( tempArr );
				
		//	tempArr.aName = 'man_npc_2haxe_attack_04_lp_spells'; 					tempArr.speed = 1.3;	tempArr.angle = 50;		???
		//		aThrust.PushBack( tempArr );
	}
	function fill_farAttackAnims()
	{
		aFar.Clear();
			tempArr.aName = 'man_npc_2hspear_attack_special_01_rp_spells'; 			tempArr.speed = 1.1;	tempArr.angle = 30;		tempArr.waitTime = 0.50;
				aFar.PushBack( tempArr );	
			tempArr.aName = 'man_npc_2hspear_attack_special_02_rp_spells'; 			tempArr.speed = 1.2;	tempArr.angle = 30;		tempArr.waitTime = 0.50;
				aFar.PushBack( tempArr );	
			tempArr.aName = 'man_npc_2hspear_attack_special_03_rp_spells'; 			tempArr.speed = 1.4;	tempArr.angle = 30;		tempArr.waitTime = 0.50;
				aFar.PushBack( tempArr );	
			tempArr.aName = 'man_npc_2hspear_attack_special_04_rp_spells'; 			tempArr.speed = 1.3;	tempArr.angle = 30;		tempArr.waitTime = 0.50;
				aFar.PushBack( tempArr );	
	}
	function fill_shieldAttackAnims()
	{
		aShield.Clear();
			tempArr.aName = 'attack_idle_forward_spells'; 			tempArr.speed = 1.3;	tempArr.angle = 30;		tempArr.waitTime = 0.54;	//	1,1,0.8
				aShield.PushBack( tempArr );	
			tempArr.aName = 'attack_counter_forward_spells'; 		tempArr.speed = 1.2;	tempArr.angle = 30;		tempArr.waitTime = 1.0;
				aShield.PushBack( tempArr );	
			tempArr.aName = 'attack_shield_thrust_spells'; 			tempArr.speed = 1.0;	tempArr.angle = 30;		tempArr.waitTime = 0.80;
				aShield.PushBack( tempArr );	
			tempArr.aName = 'attack_swing_shield_spells'; 			tempArr.speed = 1.2;	tempArr.angle = 30;		tempArr.waitTime = 0.80;
				aShield.PushBack( tempArr );	
			tempArr.aName = 'attack_thrust_shield_spells'; 			tempArr.speed = 1.0;	tempArr.angle = 30;		tempArr.waitTime = 0.80;	//	1,1,0.9
				aShield.PushBack( tempArr );	
			tempArr.aName = 'attack_guard_forward_spells'; 			tempArr.speed = 1.1;	tempArr.angle = 30;		tempArr.waitTime = 1.00;
				aShield.PushBack( tempArr );	
	}
	
	event OnEventMCombatLightAttack()
	{
		if ( aThrust.Size() <= 0 )
		{
			fill_thrustAttackAnims();
		}
		
		i = RandRange( aThrust.Size() );				if ( parent.enableForced 		)	{ i = parent.forcedInd; }
		attackAnim = aThrust[ i ].aName;				
		animSpeed = aThrust[ i ].speed;              if ( parent.enableForced && parent.forcedSpeed != 0 	)	{ animSpeed = parent.forcedSpeed; }
		parent.curAttAngle = aThrust[ i ].angle;		
		sleepTime = aThrust[ i ].waitTime;
		aThrust.EraseFast( i );						if ( parent.enableForced		)	{ fill_thrustAttackAnims(); }
		
		parent.animType = ATS_Thrust;
		doAttackAnim();
	}
	event OnEventMCombatLightAttackShield()
	{
		/*
		attackAnim = 'man_npc_shield_attack_lp_03_spells';
		animSpeed = 1;
		parent.animType = ATS_ShieldAttack;
		doAttackAnim();
		*/
	}
	event OnEventMCombatLightAttackDtap()
	{
		if ( aFar.Size() <= 0 )
		{
			fill_farAttackAnims();
		}
		
		i = RandRange( aFar.Size() );				if ( parent.enableForced 		)	{ i = parent.forcedInd; }
		attackAnim = aFar[ i ].aName;               
		animSpeed = aFar[ i ].speed;                if ( parent.enableForced && parent.forcedSpeed != 0 	)	{ animSpeed = parent.forcedSpeed; }
		parent.curAttAngle = aFar[ i ].angle;
		sleepTime = aFar[ i ].waitTime;
		aFar.EraseFast( i );						if ( parent.enableForced		)	{ fill_farAttackAnims(); }
		
		parent.animType = ATS_Far;
		doAttackAnim();
	
	}
	event OnEventMCombatHeavyAttack()
	{
		if ( aSlash.Size() <= 0 )
		{
			fill_slashAttackAnims();
		}
	
		i = RandRange( aSlash.Size() );				if ( parent.enableForced 		)	{ i = parent.forcedInd; }
		attackAnim = aSlash[ i ].aName;				
		animSpeed = aSlash[ i ].speed;				if ( parent.enableForced && parent.forcedSpeed != 0 	)	{ animSpeed = parent.forcedSpeed; }
		parent.curAttAngle = aSlash[ i ].angle;
		sleepTime = aSlash[ i ].waitTime;
		aSlash.EraseFast( i );						if ( parent.enableForced		)	{ fill_slashAttackAnims(); }
		
		parent.animType = ATS_HeavySlash;
		doAttackAnim();
	}
	event OnEventMCombatHeavyAttackDtap()
	{
		//theGame.witcherLog.AddMessage("<font size=\"40\">" + "LIGHT DOUBLE TAP" + "</font>"  );
		parent.animType = ATS_Special;
		doAttackAnim();
		//doSpecialSpearSpell();
	}
	event OnEventMCombatHeavyAttackShield()
	{
		if ( aShield.Size() <= 0 )
		{
			fill_shieldAttackAnims();
		}
		
		i = RandRange( aShield.Size() );				if ( parent.enableForced 		)	{ i = parent.forcedInd; }
		attackAnim = aShield[ i ].aName;				
		animSpeed = aShield[ i ].speed;             	if ( parent.enableForced && parent.forcedSpeed != 0 	)	{ animSpeed = parent.forcedSpeed; }
		parent.curAttAngle = aShield[ i ].angle;		
		sleepTime = aShield[ i ].waitTime;
		aShield.EraseFast( i );							if ( parent.enableForced		)	{ fill_shieldAttackAnims(); }
		
		parent.animType = ATS_ShieldAttack;
		doAttackAnim();
	}
	
	
	event OnStartAttackSpells( animEventName : name, animEventType : EAnimationEventType, animInfo : SAnimationEventAnimInfo )
	{
	}
	
	function doAttackAnim()
	{
		parent.bufferedAction = ATS_None;
		
		if ( parent.animType == ATS_Special && parent.canPerformAttack && parent.canAttackInternal() )
		{
			doSpecialSpearSpell();
		}
		else
		if ( parent.canPerformAttack && parent.canAttackInternal( parent.animType ) )
		{
			doAttackAnimForReal();
		}
		else
		{
			parent.animType = ATS_None;
		}
	}
	
	function interruptSpecials()
	{
		if ( spearThrowing )
		{
			spearThrow.AddTimer('safe_destroy', 0);
		}
	}

	event OnPerformSpecialAnim( sp : ESpellsAnimType )
	{
		parent.bufferedAction = ATS_None;
		
		if ( sp == ATS_SpearThrow )
		{
			parent.animType = ATS_SpearThrow;
			doSpecialSpearThrow();
		}
		else 
		if ( sp == ATS_ShieldAttack )
		{
			parent.animType = ATS_ShieldAttack;
			doSpecialShieldSweep();
		}
		else 
		if ( sp == ATS_Charge )
		{
			parent.animType = ATS_Charge;
			doSpecialChargeAttack();
		}
		else 
		if ( sp == ATS_Combo )
		{
			parent.animType = ATS_Combo;
			doSpecialComboAttack();
		}
		
		
	}
	
	entry function doSpecialComboAttack()
	{
		var movementAdjustor						: CMovementAdjustor;
		var ticket 									: SMovementAdjustmentRequestTicket;
		var initpos, pos, newPos					: Vector;
		var sleep0, sleep1, sleep2, sleep0_0		: float;
		var slideDist, addOffset, distance, heading	: float;
	
		if ( thePlayer.GetStaminaActionCost( ESAT_LightAttack ) > 0 )
		{
			thePlayer.PauseStaminaRegen( 'SpellsAddCombatAction' );
		}
	
		parent.getActorTarget();
		
		GetSummonedShield().OnDeattachSummonedShield( true );

		//Spells_drain_stamina_custom( parent.staminaCostSp, 0.5 );
		
		parent.theta_weapon.PlayEffect('appear_blink_hit_add');
		parent.AddTimer('playBlinkHitAdd', 0.025, true );
		
		
		parent.canPerformAttack = false;
		
		sett.blendIn = 0.2f;
		sett.blendOut = 0.5f;
		
		parent.setSpeed( 1 );
	
		parent.vanillaLspecial = false;
		parent.vanillaHspecial = false;
	
		parent.RemoveTimer( 'failsafe_cancel' );
		parent.AddTimer('failsafe_cancel', 6 );
		
		thePlayer.BlockAllActions( 'MagicSpellsAddCombat', true, actionBlockingExceptions );
		//thePlayer.BlockAction( EIAB_SwordAttack, 'MagicSpellsAddCombat' );
		//thePlayer.BlockAction( EIAB_LightAttacks, 'MagicSpellsAddCombat' );
		//thePlayer.BlockAction( EIAB_HeavyAttacks, 'MagicSpellsAddCombat' );
		thePlayer.BlockAction( EIAB_SpecialAttackLight, 'MagicSpellsAddCombat' );
		thePlayer.BlockAction( EIAB_SpecialAttackHeavy, 'MagicSpellsAddCombat' );

		parent.RemoveTimer( 'rotation_sliding_function' );
		
		parent.slidingTo = false;
		if ( parent.actorTarget && parent.actorTarget.IsAlive() && !theGame.GetInGameConfigWrapper().GetVarValue('magic_spells_main', 'cast_swordspells_to_camera') )
		{
			parent.towardsTarget = true;
		}
		else
		{
			parent.towardsTarget = false;
		}
		parent.AddTimer('rotation_sliding_function', 0.0001, true );

		sleepTime = 0;

		GetMagicVigil().set_is_in_custom_anim( true );
		GetMagicVigil().set_can_interrupt( true );

		parent.MCombatRegisterAddListeners();
		theInput.RegisterListener( GetMagicVigil(),						'OnLockAndGuardSpells', 				'LockAndGuard' );

		if ( RandF()>0.5 )
		{
			thePlayer.GetRootAnimatedComponent().PlaySlotAnimationAsync( 'man_mage_melee_attack_03_addCSpells', 'PLAYER_SLOT', sett );							// 3.35 

			Sleep( 1.70 / thePlayer.GetAnimationTimeMultiplier() );				// 1.70																	
		
			//theGame.witcherLog.AddMessage("<font size=\"40\">" + "NEXT " + "</font>"  );
			thePlayer.GetRootAnimatedComponent().PlaySlotAnimationAsync( 'man_mage_melee_attack_04_addCSpells', 'PLAYER_SLOT', sett );							
		
			Sleep( 2.31 / thePlayer.GetAnimationTimeMultiplier() );				// 2.31
		
			thePlayer.GetRootAnimatedComponent().PlaySlotAnimationAsync( '', 'PLAYER_SLOT', sett );
		}
		else
		{
			thePlayer.GetRootAnimatedComponent().PlaySlotAnimationAsync( 'man_mage_melee_attack_04_addCSpells', 'PLAYER_SLOT', sett );							

			Sleep( 1.90 / thePlayer.GetAnimationTimeMultiplier() );				// 																
		
			//theGame.witcherLog.AddMessage("<font size=\"40\">" + "NEXT " + "</font>"  );
			thePlayer.GetRootAnimatedComponent().PlaySlotAnimationAsync( 'man_mage_melee_attack_03_addCSpells', 'PLAYER_SLOT', sett );							// 3.35 
		
			Sleep( 1.90 / thePlayer.GetAnimationTimeMultiplier() );				// 
		
			thePlayer.GetRootAnimatedComponent().PlaySlotAnimationAsync( '', 'PLAYER_SLOT', sett );
		}
		
		GetMagicVigil().set_can_interrupt( false );
		GetMagicVigil().set_is_in_custom_anim( false );
		
		parent.RemoveTimer('playBlinkHitAdd' );
		
		vigilACwaitingInput();
	}
	
	
	entry function doSpecialSpearThrow()
	{
		var targetPosition						: Vector;
		var endCastStamp						: float;
		var slotMatrix							: Matrix;
		var pitch, fHandPitch 					: float;
		var waitAgain							: float;
		var rot 								: EulerAngles;
		var debugScale							: bool;
		var pitch2								: float;
		
		if ( thePlayer.GetStaminaActionCost( ESAT_LightAttack ) > 0 )
		{
			thePlayer.PauseStaminaRegen( 'SpellsAddCombatAction' );
		}
		
		debugScale = false;
		
		if ( !theSound.SoundIsBankLoaded("monster_golem_dao.bnk") )
		{
			theSound.SoundLoadBank( "monster_golem_dao.bnk", true );
		}
		
		spearThrowing = true;
		
		parent.shouldAttachBack = false;
		
		parent.canPerformAttack = false;
		
		sett.blendIn = 0.5f;
		sett.blendOut = 0.5f;
		
		GetSummonedShield().OnDeattachSummonedShield( true );
		
		parent.setSpeed( 1 );
	
		parent.vanillaLspecial = false;
		parent.vanillaHspecial = false;
	
		//parent.theta_weapon.PlayEffect('second_eff');
	
		parent.RemoveTimer( 'failsafe_cancel' );
		parent.AddTimer('failsafe_cancel', 3 );
		
		parent.RemoveTimer( 'rotation_sliding_function' );
		
		parent.getActorTarget();
	
		thePlayer.BlockAllActions( 'MagicSpellsAddCombat', true, actionBlockingExceptions );
		//thePlayer.BlockAction( EIAB_SwordAttack, 'MagicSpellsAddCombat' );
		//thePlayer.BlockAction( EIAB_LightAttacks, 'MagicSpellsAddCombat' );
		//thePlayer.BlockAction( EIAB_HeavyAttacks, 'MagicSpellsAddCombat' );
		thePlayer.BlockAction( EIAB_SpecialAttackLight, 'MagicSpellsAddCombat' );
		thePlayer.BlockAction( EIAB_SpecialAttackHeavy, 'MagicSpellsAddCombat' );

		sleepTime = 0;
		
		GetMagicVigil().set_is_in_custom_anim( true );
		GetMagicVigil().set_can_interrupt( true );

		parent.MCombatRegisterAddListeners();
		theInput.RegisterListener( GetMagicVigil(),						'OnLockAndGuardSpells', 				'LockAndGuard' );
		
		thePlayer.GetRootAnimatedComponent().PlaySlotAnimationAsync( 'man_npc_longsword_attack_h_02_rp_spells', 'PLAYER_SLOT', sett );
		
		spearThrow = (SpellsSpearThrow)theGame.CreateEntity( getQSSpawner().AddCombat.theta_spear_throw, thePlayer.GetWorldPosition() );
		spearThrow.CreateAttachment( thePlayer, 'r_weapon', Vector( 0, 0, 0.4 ) );
		spearThrow.AddTag( 'spells_custom_projs' );
		spearThrow.AddTag( 'spells_from_sign' );
		spearThrow.PlayEffect('second_eff');
		spearThrow.AddTimer('safe_destroy', 2);
		spearThrow.PlayEffect('appear_blink_hit');
		spearThrow.AddTimer('effect1', 0.05, true );
		
		//////
		parent.slidingTo = false;
		if ( parent.actorTarget && parent.actorTarget.IsAlive() )
		{
			parent.towardsTarget = true;
			parent.offsetHeading = -5;
		}
		else
		{
			parent.towardsTarget = false;
		}
		parent.AddTimer('rotation_sliding_function', 0.0001, true );
		/////
		
		//thePlayer.WaitForAnimationEvent( 'SpearThrowSpells', 2 );
		
		Sleep( 0.75 / thePlayer.GetAnimationTimeMultiplier() );		// 0.75 -- 0.85
		
		parent.theta_weapon.BreakAttachment();
		parent.theta_weapon.Teleport( thePlayer.GetWorldPosition() + Vector( 0, 0, -10 ) );
		parent.theta_weapon.AddTag('shouldAttachBack');
		parent.shouldAttachBack = true;
		
		if ( parent.actorTarget && parent.actorTarget.IsAlive() )
		{
			targetPosition = parent.actorTarget.GetBoneWorldPosition( spells_get_pelvis_name( parent.actorTarget ) );
			targetPosition.Z += 0.3;
		}
		else
		{
			targetPosition = spearThrow.GetWorldPosition() + thePlayer.GetHeadingVector()*10;
			targetPosition.Z += 0.3;
		}
		
		/*
		if ( debugScale ) { setTimeScaleSpellsDebug( 0.01, 0 ); }
		
		getAnglePitchBetweenTwoVecsSpells( thePlayer.GetWorldPosition() + Vector( 0, 0, 1 ), targetPosition, pitch, fHandPitch );
		getAnglePitchBetweenTwoVecsSpells( spearThrow.GetWorldPosition(), targetPosition, pitch2, fHandPitch );
		while( AbsF( pitch2 - pitch ) > 5 )
		{
			getAnglePitchBetweenTwoVecsSpells( spearThrow.GetWorldPosition(), targetPosition, pitch2, fHandPitch );
			Sleep( 0.0001f );
		}
		*/
		
		getAnglePitchBetweenTwoVecsSpells( spearThrow.GetWorldPosition(), targetPosition, pitch, fHandPitch );
		fHandPitch = ClampF( fHandPitch, -0.8, 0.8 );
		fHandPitch *= 0.5;
		waitAgain = ( 0.4 - fHandPitch ) * 0.05;				//	0.8 <--> -0.8
		
		//if ( debugScale ) { setTimeScaleSpellsDebug( 0.01, 0 ); }
		Sleep( waitAgain / thePlayer.GetAnimationTimeMultiplier() );
		
		//theGame.witcherLog.AddMessage("<font size=\"40\">" + fHandPitch + " | " + waitAgain + "</font>"  );
		
		spearThrow.Init(thePlayer);
		
		spearThrow.BreakAttachment();
		rot = spearThrow.GetWorldRotation();
		rot.Pitch = pitch;
		
		spearThrow.BreakAttachment();
		
		spearThrow.ShootProjectileAtPosition(0, 25, targetPosition );
		spearThrow.RemoveTimer('safe_destroy');
		spearThrow.DestroyAfter(10);
		
		Spells_drain_stamina_custom( parent.staminaCostSp, 0.5 );
		
		spearThrowing = false;
		
		parent.RemoveTimer( 'rotation_sliding_function' );
		
		//Sleep( 0.02 / thePlayer.GetAnimationTimeMultiplier() );
		
		//if ( debugScale ) { setTimeScaleSpellsDebug( 0.01, 1 ); }

		
		Sleep( 0.7 / thePlayer.GetAnimationTimeMultiplier() );
		
		vigilACwaitingInput();
	}
	
	entry function doSpecialShieldSweep()
	{
		if ( thePlayer.GetStaminaActionCost( ESAT_LightAttack ) > 0 )
		{
			thePlayer.PauseStaminaRegen( 'SpellsAddCombatAction' );
		}
	
		GetSummonedShield().OnAttachSummonedShield( true );

		parent.getActorTarget();
		
		parent.slidingTo = false;
		if ( parent.actorTarget && parent.actorTarget.IsAlive() && !theGame.GetInGameConfigWrapper().GetVarValue('magic_spells_main', 'cast_swordspells_to_camera') )
		{
			parent.towardsTarget = true;
		}
		else
		{
			parent.towardsTarget = false;
		}
		parent.AddTimer('rotation_sliding_function', 0.0001, true );
		
		parent.theta_weapon.PlayEffect('appear_blink_hit');
		parent.AddTimer('playBlinkHit', 0.025, true );
		GetSummonedShield().PlayEffect('deflect_projectile');
		parent.AddTimer('playShieldHit', 0.4, true );
		
		Spells_drain_stamina_custom( parent.staminaCostSp, 0.5 );
		
			thePlayer.SetImmortalityMode( AIM_Invulnerable, AIC_Combat );
			thePlayer.SetCanPlayHitAnim(false);
			thePlayer.AddBuffImmunity_AllNegative('vigilAddCOmbatInv', false);
			parent.invulnerable = true;
		
		parent.canPerformAttack = false;
		
		sett.blendIn = 0.5f;
		sett.blendOut = 0.5f;
		
		parent.setSpeed( 1 );
	
		parent.vanillaLspecial = false;
		parent.vanillaHspecial = false;
	
		parent.RemoveTimer( 'failsafe_cancel' );
		parent.AddTimer('failsafe_cancel', 3 );
		
		thePlayer.BlockAllActions( 'MagicSpellsAddCombat', true, actionBlockingExceptions );
		//thePlayer.BlockAction( EIAB_SwordAttack, 'MagicSpellsAddCombat' );
		//thePlayer.BlockAction( EIAB_LightAttacks, 'MagicSpellsAddCombat' );
		//thePlayer.BlockAction( EIAB_HeavyAttacks, 'MagicSpellsAddCombat' );
		thePlayer.BlockAction( EIAB_SpecialAttackLight, 'MagicSpellsAddCombat' );
		thePlayer.BlockAction( EIAB_SpecialAttackHeavy, 'MagicSpellsAddCombat' );

		sleepTime = 0;
		
		thePlayer.GetRootAnimatedComponent().PlaySlotAnimationAsync( 'man_npc_shield_attack_lp_03_spells', 'PLAYER_SLOT', sett );
		
		Sleep( 1 / thePlayer.GetAnimationTimeMultiplier() );
		
		thePlayer.GetRootAnimatedComponent().PlaySlotAnimationAsync( '', 'PLAYER_SLOT', sett );
		
			thePlayer.SetImmortalityMode( AIM_None, AIC_Combat );	
			thePlayer.SetCanPlayHitAnim(true);
			thePlayer.RemoveBuffImmunity_AllNegative('vigilAddCOmbatInv');
			parent.invulnerable = false;
						
		parent.RemoveTimer('playBlinkHit' );
		parent.RemoveTimer('playShieldHit' );
		parent.RemoveTimer( 'rotation_sliding_function' );
		
		vigilACwaitingInput();
	}
	
	entry function doSpecialChargeAttack()
	{
		var movementAdjustor						: CMovementAdjustor;
		var ticket 									: SMovementAdjustmentRequestTicket;
		var initpos, pos, newPos					: Vector;
		var sleep0, sleep1, sleep2, sleep0_0		: float;
		var slideDist, addOffset, distance, heading	: float;
	
		if ( thePlayer.GetStaminaActionCost( ESAT_LightAttack ) > 0 )
		{
			thePlayer.PauseStaminaRegen( 'SpellsAddCombatAction' );
		}
	
		parent.getActorTarget();
		
		if ( !parent.actorTarget || !parent.actorTarget.IsAlive() )
		{
			attackAnimEnd();
		}
		GetSummonedShield().OnDeattachSummonedShield( true );

		Spells_drain_stamina_custom( parent.staminaCostSp, 0.5 );
		
		parent.canPerformAttack = false;
		
		sett.blendIn = 0.2f;
		sett.blendOut = 0.5f;
		
		parent.setSpeed( 1 );
	
		parent.vanillaLspecial = false;
		parent.vanillaHspecial = false;
	
		parent.RemoveTimer( 'failsafe_cancel' );
		parent.AddTimer('failsafe_cancel', 3 );
		
		thePlayer.BlockAllActions( 'MagicSpellsAddCombat', true, actionBlockingExceptions );
		//thePlayer.BlockAction( EIAB_SwordAttack, 'MagicSpellsAddCombat' );
		//thePlayer.BlockAction( EIAB_LightAttacks, 'MagicSpellsAddCombat' );
		//thePlayer.BlockAction( EIAB_HeavyAttacks, 'MagicSpellsAddCombat' );
		thePlayer.BlockAction( EIAB_SpecialAttackLight, 'MagicSpellsAddCombat' );
		thePlayer.BlockAction( EIAB_SpecialAttackHeavy, 'MagicSpellsAddCombat' );

		sleepTime = 0;
		
		///
		thePlayer.EnableCharacterCollisions(false);
		parent.collDisabled = true;
		thePlayer.SetImmortalityMode( AIM_Invulnerable, AIC_Combat );
		thePlayer.SetCanPlayHitAnim(false);
		thePlayer.AddBuffImmunity_AllNegative('vigilAddCOmbatInv', false);
		parent.invulnerable = true;
		///
		
		thePlayer.GetRootAnimatedComponent().PlaySlotAnimationAsync( '', 'PLAYER_SLOT', sett );
		thePlayer.SetBehaviorVariable( 'AirCollisionSide', 0, true );
		thePlayer.RaiseForceEvent( 'AirCollision' );
		
		Sleep( sleep0_0 / thePlayer.GetAnimationTimeMultiplier() );
		///
		//initpos = TraceFloor( thePlayer.GetWorldPosition() + thePlayer.GetWorldForward()*10 );
		
		//pos = TraceFloor( thePlayer.GetWorldPosition() + thePlayer.GetWorldRight()*3 + thePlayer.GetWorldForward()*5 );
		distance = VecDistance( parent.actorTarget.GetWorldPosition(), thePlayer.GetWorldPosition() );
		heading = AngleNormalize180( thePlayer.GetHeading() - NodeToNodeAngleDistance( parent.actorTarget, thePlayer ) ) + 30;
		pos = thePlayer.GetWorldPosition() + VecFromHeading( heading ) * distance;
					//+ thePlayer.GetWorldRight()*5; 
					
		//pos = 	parent.actorTarget.GetWorldPosition() + parent.actorTarget.GetWorldRight()*3;	
					
		if( !theGame.GetWorld().NavigationFindSafeSpot( pos, 0.3, 0.3 , newPos ) )
		{
			theGame.GetWorld().NavigationFindSafeSpot( pos, 0.3, 3 , newPos );
			pos = newPos;
		}
		
		movementAdjustor = thePlayer.GetMovingAgentComponent().GetMovementAdjustor();
		movementAdjustor.CancelAll();
		ticket = movementAdjustor.CreateNewRequest( 'Spells_spear_special');
		movementAdjustor.MaxRotationAdjustmentSpeed( ticket, 10000 );
		movementAdjustor.RotateTo( ticket, heading + StringToFloat( theGame.GetInGameConfigWrapper().GetVarValue( 'magic_spells_main', 'offset' ) ) );

		Sleep( 0.1 / thePlayer.GetAnimationTimeMultiplier() );

		movementAdjustor = thePlayer.GetMovingAgentComponent().GetMovementAdjustor();
		movementAdjustor.CancelAll();
		ticket = movementAdjustor.CreateNewRequest( 'Spells_spear_special');
		movementAdjustor.AdjustmentDuration( ticket, sleep0 / thePlayer.GetAnimationTimeMultiplier() );
		movementAdjustor.SlideTo(ticket, pos);
		//movementAdjustor.RotateTowards( ticket, parent.actorTarget );
		//movementAdjustor.RotateTo( ticket, VecHeading( pos ) );
		///
		
		Sleep( sleep0 / thePlayer.GetAnimationTimeMultiplier() );
		
		thePlayer.SetBehaviorVariable( 'AirCollisionSide', 2, true );
		Sleep( sleep0_0 / thePlayer.GetAnimationTimeMultiplier() );
		
		///
		slideDist = ((CMovingPhysicalAgentComponent)thePlayer.GetMovingAgentComponent()).GetCapsuleRadius()
						+	((CMovingPhysicalAgentComponent)parent.actorTarget.GetMovingAgentComponent()).GetCapsuleRadius();
		
		pos = TraceFloor( parent.actorTarget.PredictWorldPosition( sleep0 ) 
				+ VecFromHeading( AngleNormalize180( thePlayer.GetHeading() - NodeToNodeAngleDistance( parent.actorTarget, thePlayer ) ) ) );
		
		movementAdjustor = thePlayer.GetMovingAgentComponent().GetMovementAdjustor();
		movementAdjustor.CancelAll();
		ticket = movementAdjustor.CreateNewRequest( 'Spells_spear_special');
		movementAdjustor.AdjustmentDuration( ticket, sleep0 / thePlayer.GetAnimationTimeMultiplier() );
		movementAdjustor.SlideTowards( ticket, parent.actorTarget, slideDist, slideDist );
		//movementAdjustor.SlideTo(ticket, pos );
		movementAdjustor.RotateTowards( ticket, parent.actorTarget );
		///
		
		Sleep( sleep1 / thePlayer.GetAnimationTimeMultiplier() );

		thePlayer.GetRootAnimatedComponent().PlaySlotAnimationAsync( 'man_finisher_dlc_torso_rp', 'PLAYER_SLOT', sett );
		
		Sleep( ( sleep0 - sleep1 ) / thePlayer.GetAnimationTimeMultiplier() );
		
		movementAdjustor = thePlayer.GetMovingAgentComponent().GetMovementAdjustor();
		movementAdjustor.CancelAll();
		ticket = movementAdjustor.CreateNewRequest( 'Spells_spear_special');
		movementAdjustor.AdjustmentDuration( ticket, sleep2 / thePlayer.GetAnimationTimeMultiplier() );
		movementAdjustor.RotateTowards( ticket, parent.actorTarget, addOffset );
		
		Sleep( sleep2 / thePlayer.GetAnimationTimeMultiplier() );
		
		thePlayer.GetRootAnimatedComponent().PlaySlotAnimationAsync( '', 'PLAYER_SLOT', sett );
		
		///
		thePlayer.EnableCharacterCollisions(true);
		parent.collDisabled = false;
		thePlayer.SetImmortalityMode( AIM_None, AIC_Combat );	
		thePlayer.SetCanPlayHitAnim(true);
		thePlayer.RemoveBuffImmunity_AllNegative('vigilAddCOmbatInv');
		parent.invulnerable = false;
		///
		
		vigilACwaitingInput();
	}
	
	entry function doAttackAnimForReal()
	{
		var attackStamp		: float;
	
		if ( thePlayer.GetStaminaActionCost( ESAT_LightAttack ) > 0 )
		{
			thePlayer.PauseStaminaRegen( 'SpellsAddCombatAction' );
		}
	
		//theGame.witcherLog.AddMessage("<font size=\"40\">" + "doAttackAnimForReal" + "</font>"  );
		parent.wasInBeh = false;
		if ( thePlayer.GetBehaviorGraphInstanceName() == 'SpellsSpearBehavior' ) { parent.wasInBeh = true; }
		
		sett.blendIn = 0.5f;
		sett.blendOut = 0.5f;
		
		GetSummonedShield().OnDeattachSummonedShield( true );
		
		parent.setSpeed( animSpeed );
	
		parent.vanillaLspecial = false;
		parent.vanillaHspecial = false;
	
		parent.theta_weapon.PlayEffect('second_eff');
	
		parent.RemoveTimer( 'failsafe_cancel' );
		parent.AddTimer('failsafe_cancel', 3 );
		
		parent.RemoveTimer( 'rotation_sliding_function' );
		
		parent.getActorTarget();
	
		thePlayer.BlockAllActions( 'MagicSpellsAddCombat', true, actionBlockingExceptions );
	
		if ( parent.animType == ATS_Far || parent.animType == ATS_Special || parent.animType == ATS_ShieldAttack )
		{
			parent.canPerformAttack = false;
		}
	
		thePlayer.GetRootAnimatedComponent().PlaySlotAnimationAsync( attackAnim, 'PLAYER_SLOT', sett );
		attackStamp = theGame.GetEngineTimeAsSeconds();
		if ( parent.animType != ATS_Far && parent.animType != ATS_Special )
		{
			while( ( attackStamp + parent.doubleTap_window ) >= theGame.GetEngineTimeAsSeconds() )
			{
				if ( parent.specialAttackInput() )
				{
					thePlayer.GetRootAnimatedComponent().PlaySlotAnimationAsync( '', 'PLAYER_SLOT' );
					attackAnimEnd();
					return;
				}
				Sleep( theTimer.timeDelta );
			}
		}

		//thePlayer.BlockAction( EIAB_SwordAttack, 'MagicSpellsAddCombat' );
		//thePlayer.BlockAction( EIAB_LightAttacks, 'MagicSpellsAddCombat' );
		//thePlayer.BlockAction( EIAB_HeavyAttacks, 'MagicSpellsAddCombat' );
		thePlayer.BlockAction( EIAB_SpecialAttackLight, 'MagicSpellsAddCombat' );
		thePlayer.BlockAction( EIAB_SpecialAttackHeavy, 'MagicSpellsAddCombat' );
		
		parent.canPerformAttack = false;
	}
	
	event OnProcessApproachAttackSpells( animEventName : name, animEventType : EAnimationEventType, animInfo : SAnimationEventAnimInfo )
	{
		var i 				: int;
		var tmpName			: name;
	
		if( animEventType == AET_DurationStart )
		{
			parent.offsetHeading = 0;
			parent.slidingSpeed = 4;
			tmpName = GetAnimNameFromEventAnimInfo(animInfo);
			if ( tmpName == 'man_npc_2hspear_attack_04_rp_spells' )
			{
				parent.offsetHeading = -15;
			}
			
			parent.approaching = true;
			GetMagicVigil().set_is_in_custom_anim( true );
			
			parent.minSlideDistance = ((CMovingPhysicalAgentComponent)thePlayer.GetMovingAgentComponent()).GetCapsuleRadius()
							+	((CMovingPhysicalAgentComponent)parent.actorTarget.GetMovingAgentComponent()).GetCapsuleRadius() + 1;
			
			parent.slidingTo = false;
			if ( /*parent.actorTarget && parent.actorTarget.IsAlive() &&*/ parent.animType == ATS_Far )
			{
				parent.slidingTo = true;
			}
			if ( parent.actorTarget && parent.actorTarget.IsAlive() && !theGame.GetInGameConfigWrapper().GetVarValue('magic_spells_main', 'cast_swordspells_to_camera') )
			{
				parent.towardsTarget = true;
			}
			else
			{
				parent.towardsTarget = false;
				parent.slidingSpeed = 2;
			}
			
			parent.AddTimer('rotation_sliding_function', 0.0001, true );
		}
		else if ( animEventType == AET_DurationEnd )
		{
			//theGame.witcherLog.AddMessage("<font size=\"40\">" + "AET_DurationEnd " + "</font>"  );
			parent.approaching = false;
			parent.slidingTo = false;
			if ( parent.animType != ATS_SpearThrow 
				&& parent.animType != ATS_ShieldAttack 
				&& parent.animType != ATS_Charge 
				&& parent.animType != ATS_Combo 
				&& parent.animType != ATS_Special )
			{
				vigilACwaitingInput();
			}
		}
	}
	
	event OnActualAttackEnd()
	{
		//theGame.witcherLog.AddMessage("<font size=\"40\">" + "OnActualAttackEnd " + "</font>"  );
	
		//return true;
		//timeAfterAttack = theGame.GetEngineTimeAsSeconds();
		if ( !parent.approaching && parent.animType != ATS_Combo )
		{
			parent.RemoveTimer('rotation_sliding_function');
			
			if ( GetMagicVigil().is_in_custom_anim )
			{
				GetMagicVigil().set_can_interrupt( true );
				parent.MCombatRegisterAddListeners();
			}
			
			unblockVanillaActsFinisher();
		}
	}
	
	event OnEndAttackSpells( animEventName : name, animEventType : EAnimationEventType, animInfo : SAnimationEventAnimInfo )
	{
		attackAnimEnd();
	}
	event OnEndAttackShield_spells( animEventName : name, animEventType : EAnimationEventType, animInfo : SAnimationEventAnimInfo )
	{
		//theGame.witcherLog.AddMessage("<font size=\"40\">" + "END SHIELD ATTACK | " + "</font>"  );
	
	}
	
	entry function vigilACwaitingInput()
	{
		//thePlayer.ResumeStaminaRegen( 'SpellsAddCombatAction' );
	
		//theGame.witcherLog.AddMessage("<font size=\"40\">" + "WAITING START | " + sleepTime + "</font>"  );
		parent.RemoveTimer('playBlinkHit' );
		
		Sleep( 
			sleepTime / thePlayer.GetAnimationTimeMultiplier()
		);
		
		parent.animType = ATS_None;
		
		unblockVanillaActs();
		parent.canPerformAttack = true;
		
		
		if ( theInput.IsActionPressed('LockAndGuard') )
		{
			thePlayer.GetRootAnimatedComponent().PlaySlotAnimationAsync( '', 'PLAYER_SLOT' );
			if ( thePlayer.bLAxisReleased )
				thePlayer.ResetRawPlayerHeading();
			
			thePlayer.AddCounterTimeStamp(theGame.GetEngineTime());	
			thePlayer.SetGuarded(true);				
			thePlayer.OnPerformGuard();
			attackAnimEnd();
		}
		
		if ( parent.bufferedAction != ATS_None 
			&& parent.canPerformAttack 
			&& !thePlayer.IsLastEnemyKilled() 
			&& !parent.checkForFinisher() 
			&& parent.canAttackInternal( parent.bufferedAction ) )
		{
			//theGame.witcherLog.AddMessage("<font size=\"40\">" + "bufferedAction = " + parent.bufferedAction + "</font>"  );
			
			if ( parent.bufferedAction == ATS_Thrust ) 			{ OnEventMCombatLightAttack(); 				}
			if ( parent.bufferedAction == ATS_Far ) 			{ OnEventMCombatLightAttackDtap(); 			}
			if ( parent.bufferedAction == ATS_HeavySlash ) 		{ OnEventMCombatHeavyAttack(); 				}
			if ( parent.bufferedAction == ATS_Special ) 		{ OnEventMCombatHeavyAttackDtap(); 			}
			if ( parent.bufferedAction == ATS_SpearThrow ) 		{ OnPerformSpecialAnim( ATS_SpearThrow ); 	}
			if ( parent.bufferedAction == ATS_ShieldAttack ) 	{ OnPerformSpecialAnim( ATS_ShieldAttack ); }
			if ( parent.bufferedAction == ATS_Charge ) 			{ OnPerformSpecialAnim( ATS_Charge ); 		}
			if ( parent.bufferedAction == ATS_Combo ) 			{ OnPerformSpecialAnim( ATS_Combo ); 		}
			
		}
		
		while( GetMagicVigil().is_in_custom_anim )
		{
			if ( theInput.IsActionPressed('LockAndGuard') )
			{
				thePlayer.GetRootAnimatedComponent().PlaySlotAnimationAsync( '', 'PLAYER_SLOT' );
				if ( thePlayer.bLAxisReleased )
					thePlayer.ResetRawPlayerHeading();
				
				thePlayer.AddCounterTimeStamp(theGame.GetEngineTime());	
				thePlayer.SetGuarded(true);				
				thePlayer.OnPerformGuard();
				attackAnimEnd();
			}
			else
			if ( theInput.GetActionValue('GI_AxisLeftY') !=0 || theInput.GetActionValue('GI_AxisLeftX') !=0 )
			{
				thePlayer.GetRootAnimatedComponent().PlaySlotAnimationAsync( '', 'PLAYER_SLOT' );
				attackAnimEnd();
			}
			
			
			Sleep( 0.01 );
		}
		
		//theGame.witcherLog.AddMessage("<font size=\"40\">" + "WAITING END | " + "</font>"  );
		
		attackAnimEnd();
	}
	
	event OnAttackInterruptFinisher()
	{
		//theGame.witcherLog.AddMessage("<font size=\"40\">" + "OnAttackInterruptFinisher " + "</font>"  );
	
		interruptSpecials();
		OnDeactivateShieldSpells( true );
		attackAnimEnd();
		waitForFinisherEnd();
	}
	entry function waitForFinisherEnd()
	{
		//theGame.witcherLog.AddMessage("<font size=\"40\">" + "waitForFinisherEnd " + "</font>"  );
	
		parent.finisherInProgress = true;
		parent.LockEntryFunction( true );
		
		//theGame.witcherLog.AddMessage("<font size=\"40\">" + "waitForFinisherEnd START | " + "</font>"  );
		
		Sleep(0.5);
		parent.canPerformAttack = false;
		while( thePlayer.IsPerformingFinisher() )
		{
			Sleep(0.2);
		}
		parent.canPerformAttack = true;
		
		//theGame.witcherLog.AddMessage("<font size=\"40\">" + "waitForFinisherEnd END | " + "</font>"  );
		
		parent.finisherInProgress = false;
		parent.LockEntryFunction( false );
	}
	
	event OnAttackInterruptHit()
	{
		//theGame.witcherLog.AddMessage("<font size=\"40\">" + "OnAttackInterruptHit " + "</font>"  );
	
		interruptSpecials();
		OnDeactivateShieldSpells( true );
		attackAnimEnd();
	}
	event OnAttackInterrupt( optional fromGuard : bool )
	{
		//theGame.witcherLog.AddMessage("<font size=\"40\">" + "OnAttackInterrupt " + "</font>"  );
	
		interruptSpecials();
		attackAnimEnd();
	}
	entry function attackAnimEnd()
	{
		//theGame.witcherLog.AddMessage("<font size=\"40\">" + "attackAnimEnd " + "</font>"  );
	
		thePlayer.ResumeStaminaRegen( 'SpellsAddCombatAction' );
	
		if ( parent.collDisabled ) 
		{
			thePlayer.EnableCharacterCollisions(true);
			parent.collDisabled = false;
		}
		if ( parent.invulnerable ) 
		{
			thePlayer.SetImmortalityMode( AIM_None, AIC_Combat );	
			thePlayer.SetCanPlayHitAnim(true);
			thePlayer.RemoveBuffImmunity_AllNegative('vigilAddCOmbatInv');
			parent.invulnerable = false;
		}
	
		parent.RemoveTimer( 'failsafe_cancel' );
		parent.RemoveTimer( 'rotation_sliding_function' );
		thePlayer.BlockAllActions( 'MagicSpellsAddCombat', false );
		parent.resetSpeed();
		
		parent.canPerformAttack = true;
		parent.finisherInProgress = false;
		
		parent.MCombatUnregisterAddListeners();
		theInput.RegisterListener( thePlayer.GetInputHandler(), 		'OnCbtLockAndGuard', 					'LockAndGuard' );
		
		GetMagicVigil().set_can_interrupt( false );
		GetMagicVigil().set_is_in_custom_anim( false );
		
		parent.animType = ATS_None;
		
		parent.RemoveTimer('playBlinkHit' );
		parent.RemoveTimer('playBlinkHitAdd' );
		parent.RemoveTimer('playBlinkHitAdd2' );
		parent.RemoveTimer('playBlinkHitAdd3' );
		parent.RemoveTimer('playShieldHit' );
		
		//theGame.witcherLog.AddMessage("<font size=\"40\">" + "attackAnimEnd | " + "</font>"  );
	}
	function unblockVanillaActs()
	{
		thePlayer.UnblockAction( EIAB_SwordAttack, 'MagicSpellsAddCombat' );
		thePlayer.UnblockAction( EIAB_LightAttacks, 'MagicSpellsAddCombat' );
		thePlayer.UnblockAction( EIAB_HeavyAttacks, 'MagicSpellsAddCombat' );
		thePlayer.UnblockAction( EIAB_SpecialAttackLight, 'MagicSpellsAddCombat' );
		thePlayer.UnblockAction( EIAB_SpecialAttackHeavy, 'MagicSpellsAddCombat' );
		
		thePlayer.UnblockAction( EIAB_Parry, 'MagicSpellsAddCombat' );
	}
	
	function unblockVanillaActsFinisher()
	{
		//thePlayer.UnblockAction( EIAB_Interactions, 'MagicSpellsAddCombat' );
	}
	
	event OnAllowBlendSpells( animEventName : name, animEventType : EAnimationEventType, animInfo : SAnimationEventAnimInfo )
	{
		var tmpname : name;
	
		return true;
	
		if ( animEventType == AET_DurationStart )
		{
			//tmpname = attackAnim;
			
		}
		
		/*
		if ( attackAnim != tmpname )
		{
			tmpname = attackAnim;
		}
		
		if ( !parent.canPerformAttack )
		{
			
			thePlayer.GetRootAnimatedComponent().PlaySlotAnimationAsync( '', 'PLAYER_SLOT' );
			attackAnimEnd();
			OnActualAttackEnd();
		}
		*/
	}
	
	entry function doSpecialSpearSpell()
	{
		var targetPosition						: Vector;
		var endCastStamp						: float;
		var slotMatrix							: Matrix;
		var pitch, fHandPitch 					: float;
		var waitAgain							: float;
		var rot 								: EulerAngles;
		var debugScale							: bool;
		var pitch2								: float;
		var effect								: CEntity;
		var effect_entity						: CEntity;
		var target								: CActor;
		var damage_action 						: W3DamageAction;
		var attAction 							: W3Action_Attack;
		var damage_value						: float;
		var actors								: array<CActor>;
		var VoidMine 							: SpellsSpearMine;
		var spearLine 							: SpellsSpearLine;
		var spearLineSpears						: SpellsSpearLineSpears;
		var shortLightning 						: W3SpellsSpearShortLightning;
		
		if ( !theSound.SoundIsBankLoaded("magic_man_mage.bnk") )
		{
			theSound.SoundLoadBank( "magic_man_mage.bnk", true );
		}
		
		parent.canPerformAttack = false;
		
		sett.blendIn = 0.5f;
		sett.blendOut = 0.5f;
		
		GetSummonedShield().OnDeattachSummonedShield( true );
		
		parent.setSpeed( 1 );
	
		parent.vanillaLspecial = false;
		parent.vanillaHspecial = false;
	
		parent.RemoveTimer( 'failsafe_cancel' );
		parent.AddTimer('failsafe_cancel', 5 );
		
		parent.RemoveTimer( 'rotation_sliding_function' );
		
		parent.getActorTarget();
	
		thePlayer.BlockAllActions( 'MagicSpellsAddCombat', true, actionBlockingExceptions );
		//thePlayer.BlockAction( EIAB_SwordAttack, 'MagicSpellsAddCombat' );
		//thePlayer.BlockAction( EIAB_LightAttacks, 'MagicSpellsAddCombat' );
		//thePlayer.BlockAction( EIAB_HeavyAttacks, 'MagicSpellsAddCombat' );
		//thePlayer.BlockAction( EIAB_SpecialAttackLight, 'MagicSpellsAddCombat' );
		//thePlayer.BlockAction( EIAB_SpecialAttackHeavy, 'MagicSpellsAddCombat' );

		sleepTime = 0;
		
		GetMagicVigil().set_is_in_custom_anim( true );
		GetMagicVigil().set_can_interrupt( true );

		parent.MCombatRegisterAddListeners();
		theInput.RegisterListener( GetMagicVigil(),						'OnLockAndGuardSpells', 				'LockAndGuard' );
		
		
		
		if ( GetWitcherPlayer().GetEquippedSign() == ST_Yrden )
		{
			if ( !theSound.SoundIsBankLoaded("magic_yennefer.bnk") )
			{
				theSound.SoundLoadBank( "magic_yennefer.bnk", true );
			}
			if ( !theSound.SoundIsBankLoaded("fx_enviro.bnk") )
			{
				theSound.SoundLoadBank( "fx_enviro.bnk", true );
			}
		
			thePlayer.GetRootAnimatedComponent().PlaySlotAnimationAsync( 'man_mage_root_attack_01_addCSpells', 'PLAYER_SLOT', sett );
			
			
			parent.theta_weapon.PlayEffect('absorb');
			parent.AddTimer('playBlinkHitAdd3', 0.025, true );
			parent.theta_weapon.SoundEvent("magic_yennefer_q310_spell_01");
			
			Sleep( 0.9 / thePlayer.GetAnimationTimeMultiplier() );
			
			//thePlayer.GetRootAnimatedComponent().PlaySlotAnimationAsync( 'man_mage_teleport_out_addCSpells', 'PLAYER_SLOT', sett );
			thePlayer.GetRootAnimatedComponent().PlaySlotAnimationAsync( 'man_mage_root_attack_end_addCSpells', 'PLAYER_SLOT', sett );
			
			
			
			parent.RemoveTimer('playBlinkHitAdd3' );
			parent.theta_weapon.StopEffect('absorb');
			parent.theta_weapon.SoundEvent('fx_amb_thunder_close');
			
			Spells_drain_stamina_custom( parent.AddCSpellsGetStaminaCost( true ), 0.5 );
			
			shortLightning = (W3SpellsSpearShortLightning)theGame.CreateEntity( getQSSpawner().AddCombat.addcombat_spear_lightning, thePlayer.GetWorldPosition() );
			//shortLightning.DestroyAfter(10);
			
			Sleep( 1 / thePlayer.GetAnimationTimeMultiplier() );
			
			//thePlayer.PlayEffect('yrden_shock');	
			
			GetMagicVigil().set_is_in_custom_anim( false );
			GetMagicVigil().set_can_interrupt( false );
		}
		else
		if ( GetWitcherPlayer().GetEquippedSign() == ST_Igni )
		{
			if ( !theSound.SoundIsBankLoaded("monster_golem_ifryt.bnk") )
			{
				theSound.SoundLoadBank( "monster_golem_ifryt.bnk", true );
			}
		
			parent.AddTimer('playBlinkHitAdd', 0.025, true );
		
			parent.slidingTo = false;
			if ( parent.actorTarget && parent.actorTarget.IsAlive() && !theGame.GetInGameConfigWrapper().GetVarValue('magic_spells_main', 'cast_swordspells_to_camera') )
			{
				parent.towardsTarget = true;
			}
			else
			{
				parent.towardsTarget = false;
			}
			parent.AddTimer('rotation_sliding_function', 0.0001, true );
		
			thePlayer.GetRootAnimatedComponent().PlaySlotAnimationAsync( 'man_mage_force_blast_03_addCSpells', 'PLAYER_SLOT', sett );
			
			Sleep( 0.5 / thePlayer.GetAnimationTimeMultiplier() );
			
			//parent.theta_weapon.SoundEvent("cmb_wildhunt_boss_weapon_swoosh");
			
			targetPosition = TraceFloor( thePlayer.GetWorldPosition() + thePlayer.GetWorldForward()*0.5 );
			
			spearLine = (SpellsSpearLine)theGame.CreateEntity( getQSSpawner().AddCombat.addcombat_spear_line, targetPosition );
			spearLine.AddTag( 'spells_custom_projs' );
			spearLine.Init(thePlayer);
			spearLine.ShootProjectileAtPosition(0,	10, TraceFloor( thePlayer.GetWorldPosition() + thePlayer.GetWorldForward()*3.5 ), 20 );
			spearLine.DestroyAfter(10);
			
			Spells_drain_stamina_custom( parent.AddCSpellsGetStaminaCost( true ), 0.5 );
			
			parent.RemoveTimer('rotation_sliding_function');
			
			Sleep( 0.5 / thePlayer.GetAnimationTimeMultiplier() );
			
			//thePlayer.PlayEffect('yrden_shock');	
			
			GetMagicVigil().set_is_in_custom_anim( false );
			GetMagicVigil().set_can_interrupt( false );
		}
		else
		if ( GetWitcherPlayer().GetEquippedSign() == ST_Axii )
		{
			if ( !theSound.SoundIsBankLoaded("monster_golem_dao.bnk") )
			{
				theSound.SoundLoadBank( "monster_golem_dao.bnk", true );
			}
		
			parent.AddTimer('playBlinkHit', 0.025, true );
		
			effect = SpellsCreateFXEntityAtPelvisTemp( getQSSpawner().AddCombat.addcombat_effects, true, parent.actorTarget );
			effect.DestroyAfter( 10 );
		
			parent.slidingTo = false;
			if ( parent.actorTarget && parent.actorTarget.IsAlive() )
			{
				parent.towardsTarget = true;
			}
			else
			{
				parent.towardsTarget = false;
			}
			parent.AddTimer('rotation_sliding_function', 0.0001, true );
		
			thePlayer.GetRootAnimatedComponent().PlaySlotAnimationAsync( 'man_mage_lightning_01_addCSpells', 'PLAYER_SLOT', sett );
			
			parent.theta_weapon.SoundEvent("cmb_weapon_swoosh_light_slow");
			
			Sleep( 0.5 / thePlayer.GetAnimationTimeMultiplier() );
			
			parent.theta_weapon.SoundEvent("cmb_wildhunt_boss_weapon_swoosh");
			
			targetPosition = TraceFloor( thePlayer.GetWorldPosition() + thePlayer.GetWorldForward()*0.5 );
			
			spearLineSpears = (SpellsSpearLineSpears)theGame.CreateEntity( getQSSpawner().AddCombat.addcombat_spear_line_spears, targetPosition );
			spearLineSpears.AddTag( 'spells_custom_projs' );
			spearLineSpears.Init(thePlayer);
			spearLineSpears.ShootProjectileAtPosition(0,	15, TraceFloor( thePlayer.GetWorldPosition() + thePlayer.GetWorldForward()*3.5 ), 20 );
			spearLineSpears.DestroyAfter(10);
			
			Spells_drain_stamina_custom( parent.AddCSpellsGetStaminaCost( true ), 0.5 );
			
			Sleep( 0.5 / thePlayer.GetAnimationTimeMultiplier() );
			
			//thePlayer.PlayEffect('yrden_shock');	
			
			GetMagicVigil().set_is_in_custom_anim( false );
			GetMagicVigil().set_can_interrupt( false );
		}
		else
		if ( GetWitcherPlayer().GetEquippedSign() == ST_Quen )
		{
			parent.AddTimer('playBlinkHitAdd2', 0.025, true );
			parent.theta_weapon.SoundEvent("cmb_wildhunt_boss_weapon_swoosh");
				
			thePlayer.GetRootAnimatedComponent().PlaySlotAnimationAsync( 'man_mage_cast_shield_01_addCSpells', 'PLAYER_SLOT', sett );
			
			Sleep( 0.5 / thePlayer.GetAnimationTimeMultiplier() );
				
			//thePlayer.PlayEffect('yrden_shock');	
				
			VoidMine = (SpellsSpearMine)theGame.CreateEntity( getQSSpawner().AddCombat.addcombat_spear_mine, TraceFloor( parent.theta_weapon.GetWorldPosition() ), thePlayer.GetWorldRotation() );
			VoidMine.startMine();
			VoidMine.AddTimer( 'completeDestroy', 20 );
			
			Spells_drain_stamina_custom( parent.AddCSpellsGetStaminaCost( true ), 0.5 );
			
			Sleep( 0.5 / thePlayer.GetAnimationTimeMultiplier() );
			
			//thePlayer.PlayEffect('yrden_shock');	
			
			GetMagicVigil().set_is_in_custom_anim( false );
			GetMagicVigil().set_can_interrupt( false );
		}
		else
		if ( GetWitcherPlayer().GetEquippedSign() == ST_Aard )
		{
			parent.AddTimer('playBlinkHit', 0.025, true );
			parent.theta_weapon.SoundEvent("cmb_wildhunt_boss_weapon_swoosh");
			
			if ( !theSound.SoundIsBankLoaded("monster_golem_dao.bnk") )
			{
				theSound.SoundLoadBank( "monster_golem_dao.bnk", true );
			}
			
			if ( !theSound.SoundIsBankLoaded("monster_nazair_guard.bnk") )
			{
				theSound.SoundLoadBank( "monster_nazair_guard.bnk", true );
			}
			
			thePlayer.GetRootAnimatedComponent().PlaySlotAnimationAsync( 'man_ger_crawl_finish_spells', 'PLAYER_SLOT', sett );
			
			Sleep( 0.6 / thePlayer.GetAnimationTimeMultiplier() );
			
			
			effect = (CEntity)theGame.CreateEntity( getQSSpawner().AddCombat.addcombat_effects, TraceFloor( parent.theta_weapon.GetWorldPosition() + thePlayer.GetWorldForward() ) );
			effect.PlayEffect('sword_ground_hit');
			effect.PlayEffect('sword_ground_hit2');
			
			//effect.PlayEffect('burn_sound');
			effect.StopAllEffectsAfter( 1 );
			effect.DestroyAfter( 10 );
			
			
			//GetMagicVigil().set_is_in_custom_anim( false );
			//GetMagicVigil().set_can_interrupt( false );
			
			actors = thePlayer.GetNPCsAndPlayersInRange( 20, 100, , FLAG_OnlyAliveActors );
			if ( actors.Size() > 0 )
			{
				//effect.SoundEvent("sign_igni_charge_begin");
				
				for( i = 0; i < actors.Size(); i += 1 )
				{
					target = actors[i];
					if ( target.IsOnGround() && spells_checkAttitude( target ) )
					{
						rot = target.GetWorldRotation();
						rot.Yaw -= 180;
						//effect_entity = (CEntity)theGame.CreateEntity( parent.addEffects_template, target.PredictWorldPosition(0.2), rot );
						effect_entity = (CEntity)theGame.CreateEntity( getQSSpawner().AddCombat.addcombat_effects, TraceFloor( target.GetWorldPosition() ), rot );
						effect_entity.PlayEffect( 'spear_pillar' );
						//effect_entity.SoundEvent("fx_fire_geralt_fire_hit");
						effect_entity.DestroyAfter(5);
						
						((CActor)target).AddAbility( 'DisableFinishers', true );
					
						attAction = new W3Action_Attack in theGame.damageMgr;
						attAction.Init( (CGameplayEntity)thePlayer, target, thePlayer, thePlayer.GetInventory().GetItemFromSlot( 'r_weapon' ), 
						theGame.params.ATTACK_NAME_HEAVY, thePlayer.GetName(), EHRT_Heavy, false, false, theGame.params.ATTACK_NAME_HEAVY, AST_DiagonalUp, ASD_DownUp, true, false, false, false, , , , , );
						
						attAction.SetSoundAttackType( 'wpn_slice' );
						
						//attAction.SetCriticalHit();
						attAction.AddEffectInfo( EET_Knockdown, 1 );
						
						theGame.damageMgr.ProcessAction( attAction );	
				
						if( !((CActor)target).IsAlive() )
						{
							//theGame.witcherLog.AddMessage("<font size=\"40\">" + "Killed" + "</font>"  );
						}
						
						/*
						if ( ( (CNewNPC)target).IsShielded( NULL ) )
						{
							( (CNewNPC)target).ProcessShieldDestruction();
						}
						*/
				
						delete attAction;
						
						((CActor)target).RemoveAbility( 'DisableFinishers' );
					}
				}
			}
			
			//Sleep( 0.2 / thePlayer.GetAnimationTimeMultiplier() );
			//GetMagicVigil().set_is_in_custom_anim( true );
			//GetMagicVigil().set_can_interrupt( true );
			
			Spells_drain_stamina_custom( parent.AddCSpellsGetStaminaCost( true ), 0.5 );
			/*
			if ( actors.Size() > 0 )
			{
				//effect.SoundEvent("sign_igni_charge_begin");
				
				for( i = 0; i < actors.Size(); i += 1 )
				{
					target = actors[i];
					
					if ( target.IsOnGround() )
					{
					}
				}
			}
			*/
			
			Sleep( 0.7 / thePlayer.GetAnimationTimeMultiplier() );
			
			//thePlayer.GetRootAnimatedComponent().PlaySlotAnimationAsync( '', 'PLAYER_SLOT', sett );
			GetMagicVigil().set_is_in_custom_anim( false );
			GetMagicVigil().set_can_interrupt( false );
			
		}
		
		vigilACwaitingInput();
		
	}
	
	
	
	event OnProcessSpellsRescaleAnim( animEventName : name, animEventType : EAnimationEventType, animInfo : SAnimationEventAnimInfo )
	{
		var i 				: int;
		var tmpName			: name;
		
		return true;
		
		blend 		= StringToFloat( theGame.GetInGameConfigWrapper().GetVarValue( 'magic_spells_main', 'blendAnim' ) );
		blendOut 	= StringToFloat( theGame.GetInGameConfigWrapper().GetVarValue( 'magic_spells_main', 'blendoutAnim' ) );
		rigOffsetX 	= StringToFloat( theGame.GetInGameConfigWrapper().GetVarValue( 'magic_spells_main', 'rigOffsetX' ) );
		rigOffsetY 	= StringToFloat( theGame.GetInGameConfigWrapper().GetVarValue( 'magic_spells_main', 'rigOffsetY' ) );
		rigOffsetZ 	= StringToFloat( theGame.GetInGameConfigWrapper().GetVarValue( 'magic_spells_main', 'rigOffsetZ' ) );
	
		if( animEventType == AET_DurationStart )
		{
			//theGame.witcherLog.AddMessage("<font size=\"40\">" + "Should rescale" + "</font>"  );
			GetMagicVigil().scaleForeignAnim( rigOffsetX, rigOffsetY, rigOffsetZ, blend );
		}
		else if ( animEventType == AET_DurationEnd )
		{
			if ( thePlayer.GetCombatIdleStance() == 0.f )
			{
				thePlayer.GetRootAnimatedComponent().PlaySlotAnimationAsync( 'man_longsword_strafe_walk_b_stop_lu', 'PLAYER_SLOT', sett );
			}
			else
			{
				thePlayer.GetRootAnimatedComponent().PlaySlotAnimationAsync( 'man_longsword_strafe_walk_b_stop_ru', 'PLAYER_SLOT', sett );
			}
			//theGame.witcherLog.AddMessage("<font size=\"40\">" + "Should rescale back" + "</font>"  );
			GetMagicVigil().scaleForeignAnim( 1, 1, 1, blendOut, true );
		}
	}
	
	event OnSpells_canDeInitAddCombat_Spear()
	{
		parent.exitingBeh = true;
		OnSpells_canDeInitAddCombat_Spear_Func();
	}
	entry function OnSpells_canDeInitAddCombat_Spear_Func()
	{
		var stupidArray 					: array< name >;
		var animsett						: SAnimatedComponentSlotAnimationSettings;
	
		parent.LockEntryFunction( true );
		
		animsett.blendIn = 1;
		animsett.blendOut = 1;
		thePlayer.GetRootAnimatedComponent().PlaySlotAnimationAsync( 'locomotion_idle', 'PLAYER_SLOT', animsett );
		
		animsett.blendIn = 1;
		thePlayer.GetRootAnimatedComponent().PlaySlotAnimationAsync( 'locomotion_idle', 'PLAYER_SLOT', animsett );

		Sleep( 0.05 / thePlayer.GetAnimationTimeMultiplier() );
		
		thePlayer.GetRootAnimatedComponent().PlaySlotAnimationAsync( '', 'PLAYER_SLOT', animsett );
		
		///////////////
		stupidArray.Clear();
		stupidArray.PushBack( 'Gameplay' );
		thePlayer.ActivateAndSyncBehaviors( stupidArray );
		////////////////
		
		parent.exitingBeh = false;
		
		parent.LockEntryFunction( false );
		
		parent.GotoState( 'Magic_AdditionalCombat_WaitingState' );
	}
	entry function exitSpearBeh()
	{
		var stupidArray : array< name >;
		
		parent.beh_activated = false;
		
		parent.LockEntryFunction(true);
		stupidArray.Clear();
		if ( GetMagicVigil().customBehName != '' )
		{
			stupidArray.PushBack( GetMagicVigil().customBehName );
		}
		else
		{
			stupidArray.PushBack( 'Gameplay' );
		}
		thePlayer.ActivateAndSyncBehaviors( stupidArray );
		//theGame.witcherLog.AddMessage("<font size=\"40\">" + "BEH DEACT " + "</font>"  );
		parent.LockEntryFunction(false);
	}
	
	event OnLeaveState( nextStateName : name )
	{
		thePlayer.ResumeStaminaRegen( 'SpellsAddCombatAction' );
	
		FactsAdd("vigil_addCombat_blades_deactivated",,1);
	
		parent.active = false;
		
		thePlayer.GetInventory().GetItemEntityUnsafe(thePlayer.GetInventory().GetItemFromSlot('r_weapon')).SetHideInGame( false );
	
		if ( thePlayer.GetBehaviorGraphInstanceName() == 'SpellsSpearBehavior' )
		{
			//theGame.witcherLog.AddMessage("<font size=\"40\">" + "ActivateAndSyncBehavior " + "</font>"  );
			exitSpearBeh();
		}
		
		//if ( thePlayer.GetCurrentStateName() == 'CombatSilver' || thePlayer.GetCurrentStateName() == 'CombatSteel' || thePlayer.GetCurrentStateName() == 'CombatFists' ) 
		
		if ( 	!thePlayer.IsSwimming()
			&&	!theGame.IsDialogOrCutscenePlaying() 
			&& 	!thePlayer.IsInNonGameplayCutscene()
			&& 	!thePlayer.IsInGameplayScene()
			&& 	!theGame.IsCurrentlyPlayingNonGameplayScene()
			
			&& 	thePlayer.IsInCombat() 
			//|| theGame.IsFading()
			//|| theGame.IsBlackscreen() 
			) 
		{
			thePlayer.GotoState( 'Combat' );
			thePlayer.SetPlayerCombatStance( PCS_AlertNear, true );
			/*
			thePlayer.GotoState( 'Exploration' );
			if ( thePlayer.GetCurrentMeleeWeaponType() == PW_Steel )
			{	
				thePlayer.GotoState( 'CombatSteel' );
			}
			else
			{
				thePlayer.GotoState( 'CombatSilver' );
			}
			*/
		}
		
		parent.shield_activated = false;
		GetSummonedShield().OnDeattachSummonedShield( true );
		GetSummonedShield().DestroyAfter(0.1);
		
		parent.RemoveTimer( 'failsafe_cancel' );
		parent.RemoveTimer( 'rotation_sliding_function' );
		
		thePlayer.BlockAllActions( 'MagicSpellsAddCombat', false );
		///
		/*
		thePlayer.UnblockAction( EIAB_Interactions, 		'MagicSpellsAddCombatExtra' );
		thePlayer.UnblockAction( EIAB_FastTravel, 			'MagicSpellsAddCombatExtra' );
		thePlayer.UnblockAction( EIAB_FastTravelGlobal, 	'MagicSpellsAddCombatExtra' );
		thePlayer.UnblockAction( EIAB_MountVehicle, 		'MagicSpellsAddCombatExtra' );
		thePlayer.UnblockAction( EIAB_OpenMeditation, 		'MagicSpellsAddCombatExtra' );
		thePlayer.UnblockAction( EIAB_MeditationWaiting, 	'MagicSpellsAddCombatExtra' );
		thePlayer.UnblockAction( EIAB_OpenMeditation, 		'MagicSpellsAddCombatExtra' );
		*/
		///
		
		parent.resetSpeed();
		
		theInput.RegisterListener( thePlayer.GetInputHandler(), 		'OnCbtLockAndGuard', 					'LockAndGuard' );
		parent.MCombatUnregisterAddListeners();
		parent.MCombatUnregisterListeners();
		
		GetMagicVigil().set_can_interrupt( false );
		GetMagicVigil().set_is_in_custom_anim( false );
		
		parent.theta_weapon.DestroyAllEffects();
		parent.theta_weapon.BreakAttachment();
		parent.theta_weapon.PlayEffect( 'magic_disappear' );
		parent.AddTimer('restore_player_weapon', 0.4 );
		
		///////////
		parent.canPerformAttack = true;
		
		parent.animType = ATS_None;
		
		parent.RemoveTimer('playBlinkHit' );
		parent.RemoveTimer('playBlinkHitAdd' );
		parent.RemoveTimer('playBlinkHitAdd2' );
		parent.RemoveTimer('playBlinkHitAdd3' );
		parent.RemoveTimer('playShieldHit' );
		
		if ( parent.collDisabled ) 
		{
			thePlayer.EnableCharacterCollisions(true);
			parent.collDisabled = false;
		}
		if ( parent.invulnerable ) 
		{
			thePlayer.SetImmortalityMode( AIM_None, AIC_Combat );	
			thePlayer.SetCanPlayHitAnim(true);
			thePlayer.RemoveBuffImmunity_AllNegative('vigilAddCOmbatInv');
			parent.invulnerable = false;
		}
	
		//theGame.witcherLog.AddMessage("<font size=\"40\">" + "SPEAR LEFT, NEXT = " + nextStateName + "</font>"  );
		
		parent.wasInBeh = false;
	}
	
}


state Magic_AdditionalCombat_exitState in W3MagicCombat
{
	var sett 				: SAnimatedComponentSlotAnimationSettings;

	event OnEnterState( prevStateName : name )
	{
	}
}

state Magic_AdditionalCombat_WaitingState in W3MagicCombat
{
	event OnEnterState( prevStateName : name )
	{
		//theGame.witcherLog.AddMessage("<font size=\"40\">" + "Magic_AdditionalCombat_WaitingState " + "</font>"  );
	}
}


function GetSummonedShield() : SpellsSummonedShield
{
	var shield 			 : SpellsSummonedShield;
	
	shield = (SpellsSummonedShield)theGame.GetEntityByTag( 'SpellsSummonedShield' );
	return shield;
}
statemachine class SpellsSummonedShield extends CGameplayEntity
{
	var prevStatValue 									: int;
	var active, performingCounter						: bool;
	var parryActor, counterActor						: CActor;
	var parryStart, counterStart						: float;
	var shieldAnima										: array<SpellsAttackAnims>;
	var tempArr											: SpellsAttackAnims;
	var shieldAttack 									: bool;
	var projectileCaster								: CEntity;
	var deflectStart									: float;

	event OnSpawned( spawnData : SEntitySpawnData )
	{
		AddTag('SpellsSummonedShield');
		
		thePlayer.AddAnimEventChildCallback( this,	'ProcessShieldSpells',			'OnProcessShieldSpells');
	
		GotoState('spell_summoned_shield_state');
	}
	
	event OnAttachSummonedShield( optional instant : bool ){}
	event OnDeattachSummonedShield( optional force : bool ){}
	event OnCounterEnd(){}
	event OnProcessShieldSpells( animEventName : name, animEventType : EAnimationEventType, animInfo : SAnimationEventAnimInfo ){}
	
	event OnWeaponHit(act : W3DamageAction)
	{
		//PlayEffect('aard_cone_hit');
		//theGame.witcherLog.AddMessage("<font size=\"40\">" + "OnWeaponHit = " + act.causer + "</font>"  );
	}
	
	event OnFireHit(source : CGameplayEntity)
	{
		//PlayEffect('igni_cone_hit');
		//theGame.witcherLog.AddMessage("<font size=\"40\">" + "OnFireHit " + "</font>"  );
	}
	
	event OnIgniHit( sign : W3IgniProjectile )
	{
		PlayEffect('igni_cone_hit');
	}
	event OnAardHit( sign : W3AardProjectile )
	{
		PlayEffect('aard_cone_hit');
	}
	
	timer function counter_end( deltaTime : float , id : int)
	{
		counterActor = NULL;
		performingCounter = false;
		shieldAttack = false;
	}
	
	function SetParryActor( actorAt : CActor )
	{
		parryActor = actorAt;
		parryStart = theGame.GetEngineTimeAsSeconds();
	}
	function SetCounterActor( actorAt : CActor )
	{
		counterActor = actorAt;
		counterStart = theGame.GetEngineTimeAsSeconds();
	}
	function SetProjectileCaster( caster : CEntity )
	{
		projectileCaster = caster;
		deflectStart = theGame.GetEngineTimeAsSeconds();
	}
	
	function fill_shieldAnims()
	{
		shieldAnima.Clear();
			tempArr.aName = 'man_npc_2hspear_attack_special_01_rp_spells'; 			tempArr.speed = 1.1;	tempArr.angle = 30;
				shieldAnima.PushBack( tempArr );	
			tempArr.aName = 'man_npc_2hspear_attack_special_02_rp_spells'; 			tempArr.speed = 1.2;	tempArr.angle = 30;
				shieldAnima.PushBack( tempArr );
	}
}

state spell_summoned_shield_state in SpellsSummonedShield
{
	var prevStatValue 				: int;

	event OnEnterState( prevStateName : name )
	{
	/*
		man_geralt_sword_repel_lp 						= PRT_Slash
		man_geralt_sword_sidestep_counter_left_lp		= PRT_SideStepSlash
	*/
	}
	
	event OnAttachSummonedShield( optional instant : bool )
	{
		if ( !parent.active && ( !parent.performingCounter || instant ) )
		{
			AttachSummonedShieldFunc();
		}
	}
	entry function AttachSummonedShieldFunc()
	{
		GetMagicAddCombat().setShieldActive( true );
		parent.active = true;
		
		parent.DestroyAllEffects();
		parent.BreakAttachment();
		parent.CreateAttachment( thePlayer, 'l_weapon' );
		parent.PlayEffect('magic_appear');
		parent.PlayEffect('glowing');
		parent.SoundEvent("sign_aard_warmup");
		
		
		
		buff_immunity_summoned_shield();
	}
	
	event OnDeattachSummonedShield( optional force : bool )
	{
		if ( parent.active && ( !parent.performingCounter || force ) )
		{
			DeattachSummonedShieldFunc( force );
		}
	}
	entry function DeattachSummonedShieldFunc( optional force : bool )
	{
		//parent.LockEntryFunction( true );
		
		//theGame.witcherLog.AddMessage("<font size=\"40\">" + "Deattach START" + "</font>"  );
	
		parent.DestroyAllEffects();
	
		GetMagicAddCombat().setShieldActive( false );
		parent.active = false;
		
		parent.SoundEvent("sign_aard_warmup");
		parent.PlayEffect('magic_disappear');
		Sleep(0.4);
		parent.BreakAttachment();
		parent.CreateAttachment( thePlayer, , Vector( 0, 0, -100 ) );
		
		//theGame.witcherLog.AddMessage("<font size=\"40\">" + "Deattach END" + "</font>"  );
		
		//parent.LockEntryFunction( false );
		
		buff_immunity_summoned_shield();
	}
	
	entry function buff_immunity_summoned_shield()
	{
		if ( !theSound.SoundIsBankLoaded("magic_imlerith.bnk") )
		{
			theSound.SoundLoadBank( "magic_imlerith.bnk", true );
		}
		if ( !theSound.SoundIsBankLoaded("magic_yennefer.bnk") )
		{
			theSound.SoundLoadBank( "magic_yennefer.bnk", true );
		}
		
		while( true )
		{
			if ( parent.active )
			{
				thePlayer.AddBuffImmunity	( EET_Stagger,					'theta_shield_spells', false);
				thePlayer.AddBuffImmunity	( EET_LongStagger,				'theta_shield_spells', false);
				thePlayer.AddBuffImmunity	( EET_Knockdown,				'theta_shield_spells', false);
				thePlayer.AddBuffImmunity	( EET_HeavyKnockdown,			'theta_shield_spells', false);
				thePlayer.AddBuffImmunity	( EET_KnockdownTypeApplicator,	'theta_shield_spells', false);
				
				if ( parent.projectileCaster && ( parent.deflectStart + 0.5 ) >= theGame.GetEngineTimeAsSeconds() )
				{
					if ( AbsF( NodeToNodeAngleDistance( parent.projectileCaster, thePlayer) ) > 120 )
					{
						shieldRotation( ((CNode) parent.projectileCaster) );
					}
				}
				else
				{
					parent.projectileCaster = NULL;
				}
				
				if ( thePlayer.GetBehaviorVariable( 'combatActionType' ) == (int)CAT_Parry && thePlayer.IsInCombatAction() )
				{
					if ( parent.parryActor && parent.parryActor.IsAlive() && ( parent.parryStart + 0.5 ) >= theGame.GetEngineTimeAsSeconds() )
					{
						shieldRotation( ((CNode) parent.parryActor) );
					}
					else
					{
						parent.parryActor = NULL;
					}
					
					if ( parent.counterActor && parent.counterActor.IsAlive() )
					{
						shieldRotation( ((CNode) parent.counterActor) );
						
						parent.counterActor = NULL;
					}
					else
					{
						parent.counterActor = NULL;
					}
					
					thePlayer.GetInventory().GetItemEntityUnsafe(thePlayer.GetInventory().GetItemFromSlot('r_weapon')).DestroyEffect('light_block');
					thePlayer.GetInventory().GetItemEntityUnsafe(thePlayer.GetInventory().GetItemFromSlot('r_weapon')).DestroyEffect('heavy_block');
				}
			}
			else
			{
				thePlayer.RemoveBuffImmunity( EET_Stagger,					'theta_shield_spells');
				thePlayer.RemoveBuffImmunity( EET_LongStagger,				'theta_shield_spells');
				thePlayer.RemoveBuffImmunity( EET_Knockdown,				'theta_shield_spells');
				thePlayer.RemoveBuffImmunity( EET_HeavyKnockdown,			'theta_shield_spells');
				thePlayer.RemoveBuffImmunity( EET_KnockdownTypeApplicator,	'theta_shield_spells');
				
				parent.counterActor = NULL;
				parent.parryActor = NULL;
			}
			
				
			Sleep( 0.01 );
		}
	}
	function shieldRotation( node : CNode )
	{
		var movementAdjustor 		: CMovementAdjustor;
		var ticket_spell	 		: SMovementAdjustmentRequestTicket;	
		
		movementAdjustor = thePlayer.GetMovingAgentComponent().GetMovementAdjustor();
		ticket_spell = movementAdjustor.CreateNewRequest( 'Spells_rotation_summoned_shield');
		movementAdjustor.MaxRotationAdjustmentSpeed( ticket_spell, 1080 );
		movementAdjustor.RotateTowards( ticket_spell, node );
	}
	
	event OnProcessShieldSpells( animEventName : name, animEventType : EAnimationEventType, animInfo : SAnimationEventAnimInfo )
	{
		var tmpName : name;
	
		if( animEventType == AET_DurationStart )
		{
			OnAttachSummonedShield( true );
			
			parent.performingCounter = true;
			
			tmpName = GetAnimNameFromEventAnimInfo(animInfo);
			if ( 
					tmpName == 'man_npc_shield_attack_lp_02_spells' 
				//||	tmpName == 'man_npc_shield_attack_lp_03_spells' 
				||	tmpName == 'man_npc_shield_attack_rp_02_spells' 
				|| 	tmpName == 'man_npc_shield_attack_rp_03_spells' )
			{
				parent.shieldAttack = true;
				
				//theGame.witcherLog.AddMessage("<font size=\"40\">" + tmpName + "</font>"  );

			}
		}
		else if ( animEventType == AET_DurationEnd )
		{
			parent.counterActor = NULL;
			parent.performingCounter = false;
			parent.shieldAttack = false;
			
			GetMagicAddCombat().RemoveTimer('playBlinkHit' );
		}
	}
	event OnCounterEnd()
	{
		parent.AddTimer( 'counter_end', 0.5 );
	}
	
}




struct SpellSComboAnims
{
	var first 			: float;
	var second 			: float;
};


state Magic_AdditionalCombat_Blades in W3MagicCombat
{
	var slideTicket 							: SMovementAdjustmentRequestTicket;
	var movementAdjustor						: CMovementAdjustor;
	var actionBlockingExceptions 				: array<EInputActionBlock>;
	var aLeft, aRight, aDouble, aRHeavy			: array<float>;
	var tempArr									: SpellsAttackAnims;
	var attackAnim								: name;
	var sett 									: SAnimatedComponentSlotAnimationSettings;
	var i 										: int;
	var animSpeed, attackIndex					: float;
	var timeAfterAttack							: float;
	var sleepTime								: float;
	var blend									: float;
	var blendOut								: float;
	var rigOffsetX								: float;
	var rigOffsetY								: float;
	var rigOffsetZ								: float;
	var spearThrowing							: bool;
	var spearThrow 								: SpellsSpearThrow;
	var fake_blade_temp							: CEntityTemplate;
	var vector_attach							: Vector;
	var euler_attach							: EulerAngles;
	var dummy_anchor_temp						: CEntityTemplate;
	var r_anchor,l_anchor						: CEntity;
	var bonePosition							: Vector;
	var boneRotation							: EulerAngles;
	var approachingAction, comboInit			: bool;
	var storm_temp								: CEntityTemplate;
	var aShortCombo								: array<SpellSComboAnims>;


	event OnEnterState( prevStateName : name )
	{
		FactsAdd("vigil_addCombat_blades_activated",,1);

	
		actionBlockingExceptions.PushBack( EIAB_Movement 				);
		actionBlockingExceptions.PushBack( EIAB_RunAndSprint 			);
	  //actionBlockingExceptions.PushBack( EIAB_Roll 					);		
	  //actionBlockingExceptions.PushBack( EIAB_Dodge 					);
		actionBlockingExceptions.PushBack( EIAB_Climb 					);
		actionBlockingExceptions.PushBack( EIAB_Slide 					);
		actionBlockingExceptions.PushBack( EIAB_Sprint		 			);
		
		actionBlockingExceptions.PushBack( EIAB_SwordAttack, 			);
		actionBlockingExceptions.PushBack( EIAB_LightAttacks, 			);
		actionBlockingExceptions.PushBack( EIAB_HeavyAttacks, 			);
		actionBlockingExceptions.PushBack( EIAB_SpecialAttackLight, 	);
		actionBlockingExceptions.PushBack( EIAB_SpecialAttackHeavy, 	);
		
		actionBlockingExceptions.PushBack( EIAB_Interactions, 			);
		actionBlockingExceptions.PushBack( EIAB_InteractionAction, 		);
		
		parent.canPerformAttack = true;
		parent.active = true;
		spearThrowing = false;
		parent.MCombatRegisterListeners();
		
		
		dummy_anchor_temp = getQSSpawner().AddCombat.dummy_hand;
		
		thePlayer.GetBoneWorldPositionAndRotationByIndex( thePlayer.GetBoneIndex( 'r_hand' ), bonePosition, boneRotation );
		r_anchor = (CEntity)theGame.CreateEntity( dummy_anchor_temp, thePlayer.GetWorldPosition() );
		r_anchor.CreateAttachmentAtBoneWS( thePlayer, 'r_hand', bonePosition, boneRotation );
		
		thePlayer.GetBoneWorldPositionAndRotationByIndex( thePlayer.GetBoneIndex( 'l_hand' ), bonePosition, boneRotation );
		l_anchor = (CEntity)theGame.CreateEntity( dummy_anchor_temp, thePlayer.GetWorldPosition() );
		l_anchor.CreateAttachmentAtBoneWS( thePlayer, 'l_hand', bonePosition, boneRotation );
		
		fake_blade_temp = getQSSpawner().AddCombat.w_sithisblade_geralt;
		parent.r_blade = (CEntity)theGame.CreateEntity( fake_blade_temp, thePlayer.GetWorldPosition() + Vector( 0, 0, -10 ) );
		parent.l_blade = (CEntity)theGame.CreateEntity( fake_blade_temp, thePlayer.GetWorldPosition() + Vector( 0, 0, -10 ) );
		
		parent.r_bladeA = (CEntity)theGame.CreateEntity( fake_blade_temp, thePlayer.GetWorldPosition() + Vector( 0, 0, -10 ) );
		parent.l_bladeA = (CEntity)theGame.CreateEntity( fake_blade_temp, thePlayer.GetWorldPosition() + Vector( 0, 0, -10 ) );
		
		parent.r_blade.PlayEffect('appear_blink');
		parent.l_blade.PlayEffect('appear_blink');
		parent.r_blade.SoundEvent("sign_aard_warmup");
		parent.l_blade.SoundEvent("sign_aard_warmup");
		parent.r_blade.PlayEffect('second_eff');
		parent.l_blade.PlayEffect('second_eff');
		
		parent.r_bladeA.PlayEffect('second_eff');
		parent.l_bladeA.PlayEffect('second_eff');
		
		GetMagicEffectLeft().PlayEffect( 'd_blades_effect_l' );
		GetMagicEffectRight().PlayEffect( 'd_blades_effect_l' );
		
		thePlayer.GetInventory().GetItemEntityUnsafe(thePlayer.GetInventory().GetItemFromSlot('r_weapon')).SetHideInGame( true );
	}
	
	function fill_rightAttackAnims()
	{
		aRight.Clear();
		aRight.PushBack( 0  );	
		aRight.PushBack( 4  );	
		aRight.PushBack( 7  );	
		aRight.PushBack( 9  );	
		aRight.PushBack( 18	);	
		aRight.PushBack( 22 );	
		aRight.PushBack( 5	);	
	}
	function fill_leftAttackAnims()
	{
		aLeft.Clear();
		aLeft.PushBack( 25  );	
		aLeft.PushBack( 8	);	
		aLeft.PushBack( 10  );	
		aLeft.PushBack( 6	);	
		aLeft.PushBack( 2	);	
		aLeft.PushBack( 28  );	
	}
	function fill_doubleAttackAnims()
	{
		aDouble.Clear();
		aDouble.PushBack( 23 );	
		aDouble.PushBack( 1	);	
		aDouble.PushBack( 3	);	
		aDouble.PushBack( 11 );	
	}
	function fill_heavyRightAttackAnims()
	{
		aRHeavy.Clear();
		aRHeavy.PushBack( 23 );	
		aRHeavy.PushBack( 1  );
		aRHeavy.PushBack( 19 );	
		aRHeavy.PushBack( 20 );	
		aRHeavy.PushBack( 21 );	
		aRHeavy.PushBack( 17 );	
		aRHeavy.PushBack( 24 );
	}
	
	function fill_shortComboAttackAnims()
	{
		var aSCtmp 		: SpellSComboAnims;
		
		aShortCombo.Clear();
		aSCtmp.first = 16; aSCtmp.second = 3; 
			aShortCombo.PushBack( aSCtmp );
		aSCtmp.first = 15; aSCtmp.second = 11; 
			aShortCombo.PushBack( aSCtmp );
		aSCtmp.first = 3; aSCtmp.second = 15; 
			aShortCombo.PushBack( aSCtmp );
		aSCtmp.first = 3; aSCtmp.second = 16; 
			aShortCombo.PushBack( aSCtmp );
		aSCtmp.first = 11; aSCtmp.second = 15; 
			aShortCombo.PushBack( aSCtmp );
		aSCtmp.first = 11; aSCtmp.second = 16; 
			aShortCombo.PushBack( aSCtmp );
		aSCtmp.first = 12; aSCtmp.second = 16; 
			aShortCombo.PushBack( aSCtmp );
		aSCtmp.first = 13; aSCtmp.second = 15; 
			aShortCombo.PushBack( aSCtmp );
		aSCtmp.first = 13; aSCtmp.second = 16; 
			aShortCombo.PushBack( aSCtmp );
		aSCtmp.first = 15; aSCtmp.second = 13; 
			aShortCombo.PushBack( aSCtmp );
		aSCtmp.first = 16; aSCtmp.second = 13; 
			aShortCombo.PushBack( aSCtmp );
		aSCtmp.first = 16; aSCtmp.second = 12; 
			aShortCombo.PushBack( aSCtmp );
		aSCtmp.first = 14; aSCtmp.second = 15; 
			aShortCombo.PushBack( aSCtmp );
	}
	
	event OnChangeAttachmentBlades( val : bool )
	{
		changeAttachmentBladesProc( val );	
	}
	function changeAttachmentBladesProc( standard : bool )
	{
		//theGame.witcherLog.AddMessage("<font size=\"40\">" + "changeAttachmentBladesProc " + "</font>"  );
	
		if ( standard )
		{
			if ( thePlayer.IsDoingSpecialAttack( false ) || thePlayer.IsDoingSpecialAttack( true ) )
			{
			}
			parent.r_blade.BreakAttachment();
			parent.r_blade.CreateAttachment( thePlayer, 'r_weapon' );
			
			euler_attach.Roll = 0;
			euler_attach.Pitch = 0;
			euler_attach.Yaw = 180;
			vector_attach.X = 0;
			vector_attach.Y = 0;
			vector_attach.Z = 0;
			parent.l_blade.BreakAttachment();
			parent.l_blade.CreateAttachment( thePlayer, 'r_weapon', vector_attach, euler_attach );
			
			
			parent.r_bladeA.BreakAttachment();
			parent.r_bladeA.CreateAttachment( thePlayer, 'r_weapon' );
			parent.l_bladeA.BreakAttachment();
			parent.l_bladeA.CreateAttachment( thePlayer, 'r_weapon', vector_attach, euler_attach );
			
			parent.bladesAttachedToHands = false;
		}
		else
		{
			euler_attach.Roll = 90;
			euler_attach.Pitch = 90;
			euler_attach.Yaw = 10;
			vector_attach.X = 0.20;
			vector_attach.Y = -0.05;
			vector_attach.Z = 0.03;
			
			parent.r_blade.BreakAttachment();
			parent.r_blade.CreateAttachment( r_anchor, 	, vector_attach, euler_attach );
			parent.l_blade.BreakAttachment();
			parent.l_blade.CreateAttachment( l_anchor, 	, vector_attach, euler_attach );
			
			
			euler_attach.Roll = 90;
			euler_attach.Pitch = 90;
			euler_attach.Yaw = 10;
			vector_attach.X = 0.20;
			vector_attach.Y = -0.05;
			vector_attach.Z = -0.04;
			
			parent.r_bladeA.BreakAttachment();
			parent.r_bladeA.CreateAttachment( r_anchor, , vector_attach, euler_attach );
			parent.l_bladeA.BreakAttachment();
			parent.l_bladeA.CreateAttachment( l_anchor, , vector_attach, euler_attach );
			
			parent.RemoveTimer( 'playBlinkHitBlades' );
			parent.bladesAttachedToHands = true;
		}
	}
	
	event OnAttackInterrupt( optional fromGuard : bool )
	{
		//theGame.witcherLog.AddMessage("<font size=\"40\">" + "OnAttackInterrupt " + "</font>"  );
		AddCombatinterruptBlades( fromGuard );
	}
	event OnAttackInterruptHit()
	{
		//theGame.witcherLog.AddMessage("<font size=\"40\">" + "OnAttackInterruptHit " + "</font>"  );
	
		AddCombatinterruptBlades();
	}
	entry function AddCombatinterruptBlades( optional fromGuard : bool, optional fromSpecial : bool )
	{
		if ( !parent.bladesAttachedToHands && !fromSpecial )
		{
			changeAttachmentBladesProc( false );
		}
	
		bladesActionComplete();
		approachActionComplete();
		if ( fromGuard )
		{
			DeactBehAttackBlades();
		}
		else
		{
			thePlayer.DetachBehavior( 'SpellsBladesAttack' );
			parent.bladesBehavior = false;
		}
	}
	function bladesActionComplete()
	{
		thePlayer.ResumeStaminaRegen( 'SpellsAddCombatAction' );
	
		parent.RemoveTimer( 'rotation_sliding_function' );
		if ( !parent.vanillaHspecial && !parent.vanillaLspecial )
		{
			parent.RemoveTimer( 'playBlinkHitBlades' );
		}
	
		if ( parent.animType == ATS_ComboBlades )
		{
			parent.bladesAttachedToHands = false;
		}
		parent.animType = ATS_None;
	
		thePlayer.BlockAllActions( 'MagicSpellsAddCombat', false );
	
		theInput.RegisterListener( thePlayer.GetInputHandler(), 		'OnCbtLockAndGuard', 					'LockAndGuard' );
		parent.MCombatUnregisterAddListeners();
		
		GetMagicVigil().set_can_interrupt( false );
		GetMagicVigil().set_is_in_custom_anim( false );
	
		parent.bladeAttack = false;
		approachingAction = false;
		parent.bladeAttackProcess = false;
		comboInit = false;
	}
	
	event OnAttackInterruptFinisher()
	{
		//theGame.witcherLog.AddMessage("<font size=\"40\">" + "OnAttackInterruptFinisher " + "</font>"  );
	
		AddCombatinterruptBlades();
		waitForFinisherEndBlades();
	}
	entry function waitForFinisherEndBlades()
	{
		parent.finisherInProgress = true;
		parent.LockEntryFunction( true );
		
		//theGame.witcherLog.AddMessage("<font size=\"40\">" + "waitForFinisherEnd START | " + "</font>"  );
		
		Sleep(0.5);
		parent.canPerformAttack = false;
		while( thePlayer.IsPerformingFinisher() )
		{
			Sleep(0.2);
		}
		parent.canPerformAttack = true;
		
		//theGame.witcherLog.AddMessage("<font size=\"40\">" + "waitForFinisherEnd END | " + "</font>"  );
		
		parent.finisherInProgress = false;
		parent.LockEntryFunction( false );
	}
	
	event OnEventMCombatLightAttack()
	{
		if ( aRight.Size() <= 0 )
		{
			fill_rightAttackAnims();
		}
		
		i = RandRange( aRight.Size() );
		attackIndex = aRight[ i ];
		aRight.EraseFast( i );
		
		parent.animType = ATS_RightHandAttack;
	
		doAttackAnimBlades( attackIndex );
	}
	event OnEventMCombatLightAttackDtap()
	{
		//parent.animType = ATS_ShortCombo;
		/*
		
		if ( aRight.Size() <= 0 )
		{
			fill_rightAttackAnims();
		}
		
		i = RandRange( aRight.Size() );
		attackIndex = aRight[ i ];
		aRight.EraseFast( i );
		
		parent.animType = ATS_RightHandAttack;
	
		if ( parent.canAttackInternal() )
		{
			//bladesShortComboAnim();
			doAttackAnimBladesFinal( attackIndex, true );
		}
		else
		{
			parent.animType = ATS_None;
			parent.queuedbutton = 'None';
		}
		
		*/
		comboInit = true;
	}
	event OnEventMCombatLightAttackDtapC()
	{
		comboInit = true;
		OnEventMCombatLightAttack();
	}
	
	event OnEventMCombatHeavyAttack()
	{
		if ( aLeft.Size() <= 0 )
		{
			fill_leftAttackAnims();
		}
		
		i = RandRange( aLeft.Size() );
		attackIndex = aLeft[ i ];
		aLeft.EraseFast( i );
		
		parent.animType = ATS_LeftHandAttack;
	
		doAttackAnimBlades( attackIndex );
	}
	event OnEventMCombatHeavyAttackDtap()
	{
		if ( aRHeavy.Size() <= 0 )
		{
			fill_heavyRightAttackAnims();
		}
		
		i = RandRange( aRHeavy.Size() );
		attackIndex = aRHeavy[ i ];
		aRHeavy.EraseFast( i );
		
		parent.animType = ATS_HeavyRHandAttack;
	
		doAttackAnimBlades( attackIndex );
	}
	
	function doAttackAnimBlades( indA : float )
	{
		if ( parent.enableForced )	
		{ 
			indA = parent.forcedInd; 
		}
	
		if ( parent.canAttackInternal( parent.animType ) )
		{
			doAttackAnimBladesFinal( indA );
		}
		else
		{
			parent.animType = ATS_None;
			//parent.queuedbutton = 'None';
		}
	}
	
	event OnPerformSpecialBladesApproach()
	{
		if ( parent.canAttackInternal() && !parent.bladeAttack && !approachingAction )
		{
			bladesApproachDest();
		}
	}
	event OnPerformSpecialBladesCombo()
	{
		if ( parent.canAttackInternal() && !parent.bladeAttack )
		{
			bladesComboAnim();
		}
	}
	event OnPerformSpecialBladesSweep()
	{
		if ( parent.canAttackInternal() && !parent.bladeAttack )
		{
			doSpecialBladesSweep();
		}
	}
	
	entry function doAttackAnimBladesFinal( indA : float, optional shortCombo : bool )
	{
		var attackStamp, idleWaitStamp			: float;
		var idlePose							: name;
		var wait, blend, speed					: float;
	
		if ( thePlayer.GetStaminaActionCost( ESAT_LightAttack ) > 0 )
		{
			thePlayer.PauseStaminaRegen( 'SpellsAddCombatAction' );
		}
	
		parent.vanillaLspecial = false;
		parent.vanillaHspecial = false;
	
		changeAttachmentBladesProc( false );
	
		parent.bladeAttackProcess = true;
	
		if ( approachingAction )
		{
			approachActionComplete();
		}
		if ( parent.animType == ATS_HeavyRHandAttack || parent.animType == ATS_ShortCombo || shortCombo )
		{
			parent.bladeAttack = true;
		}
	
		GetMagicVigil().set_is_in_custom_anim( true );
		GetMagicVigil().set_can_interrupt( true );

		parent.MCombatRegisterAddListeners();
		theInput.RegisterListener( GetMagicVigil(),						'OnLockAndGuardSpells', 				'LockAndGuard' );
	
		parent.r_blade.PlayEffect('second_eff');
		parent.l_blade.PlayEffect('second_eff');
		parent.r_bladeA.PlayEffect('second_eff');
		parent.l_bladeA.PlayEffect('second_eff');
	
		parent.getActorTarget();
	
		///
		parent.slidingSpeed = 1;
		parent.slidingTo = true;
		if ( parent.actorTarget && parent.actorTarget.IsAlive() && !theGame.GetInGameConfigWrapper().GetVarValue('magic_spells_main', 'cast_swordspells_to_camera') )
		{
			parent.towardsTarget = true;
		}
		else
		{
			parent.towardsTarget = false;
		}
		parent.AddTimer('rotation_sliding_function', 0.0001, true );
		///
	
		thePlayer.BlockAllActions( 'MagicSpellsAddCombat', true, actionBlockingExceptions );
		
		thePlayer.GetRootAnimatedComponent().PlaySlotAnimationAsync( '', 'PLAYER_SLOT', sett );
	
		///
		AddBladesGetWaitTime( indA, wait, speed );
		actBehAttackBlades( indA, speed );
		///
		
		attackStamp = theGame.GetEngineTimeAsSeconds();
		while( ( attackStamp + parent.doubleTap_window ) >= theGame.GetEngineTimeAsSeconds() )
		{
			if ( parent.specialAttackInput() )
			{
				thePlayer.DetachBehavior( 'SpellsBladesAttack' );
				parent.bladesBehavior = false;
				parent.r_blade.PlayEffect('appear_blink_hit');
				parent.l_blade.PlayEffect('appear_blink_hit');
				parent.r_bladeA.PlayEffect('appear_blink_hit');
				parent.l_bladeA.PlayEffect('appear_blink_hit');
				parent.AddTimer('playBlinkHitBlades', 0.025, true );
				//changeAttachmentBladesProc( true );
				AddCombatinterruptBlades( false, true );
				return;
			}
			Sleep( theTimer.timeDelta );
		}
		
		parent.bladeAttack = true;
		
		thePlayer.BlockAction( EIAB_SpecialAttackLight, 'MagicSpellsAddCombat' );
		thePlayer.BlockAction( EIAB_SpecialAttackHeavy, 'MagicSpellsAddCombat' );
		
		Sleep( ( wait - parent.doubleTap_window ) / thePlayer.GetAnimationTimeMultiplier() );

		if ( comboInit )
		{
			bladesShortComboAnim();
		}
		
		DeactBehAttackBlades();
		bladesActionComplete();
		
		if ( theInput.IsActionPressed('LockAndGuard') )
		{
			if ( thePlayer.bLAxisReleased )
				thePlayer.ResetRawPlayerHeading();
			
			thePlayer.AddCounterTimeStamp(theGame.GetEngineTime());	
			thePlayer.SetGuarded(true);				
			thePlayer.OnPerformGuard();
		}
		
		//theGame.witcherLog.AddMessage("<font size=\"40\">" + "BLADES ATTACK COMPLETE" + "</font>"  );
	}
	
	entry function bladesShortComboAnim()
	{
		var attackStamp, idleWaitStamp			: float;
		var idlePose							: name;
		var wait, blend, speed					: float;
		var ind 								: int;
		var aSCtmp 								: SpellSComboAnims;
	
		comboInit = false;
	
		if ( thePlayer.GetStaminaActionCost( ESAT_LightAttack ) > 0 )
		{
			thePlayer.PauseStaminaRegen( 'SpellsAddCombatAction' );
		}
	
		parent.animType = ATS_ShortCombo;
	
		parent.vanillaLspecial = false;
		parent.vanillaHspecial = false;
	
		changeAttachmentBladesProc( false );
	
		parent.bladeAttackProcess = true;
	
		if ( approachingAction )
		{
			approachActionComplete();
		}
		parent.bladeAttack = true;
	
		GetMagicVigil().set_is_in_custom_anim( true );
		GetMagicVigil().set_can_interrupt( true );

		parent.MCombatRegisterAddListeners();
		theInput.RegisterListener( GetMagicVigil(),						'OnLockAndGuardSpells', 				'LockAndGuard' );
	
		parent.r_blade.PlayEffect('second_eff');
		parent.l_blade.PlayEffect('second_eff');
		parent.r_bladeA.PlayEffect('second_eff');
		parent.l_bladeA.PlayEffect('second_eff');
	
		parent.getActorTarget();
	
		///
		parent.slidingTo = false;
		if ( parent.actorTarget && parent.actorTarget.IsAlive() && !theGame.GetInGameConfigWrapper().GetVarValue('magic_spells_main', 'cast_swordspells_to_camera') )
		{
			parent.towardsTarget = true;
		}
		else
		{
			parent.towardsTarget = false;
		}
		parent.AddTimer('rotation_sliding_function', 0.0001, true );
		///
		thePlayer.BlockAllActions( 'MagicSpellsAddCombat', true, actionBlockingExceptions );
		thePlayer.GetRootAnimatedComponent().PlaySlotAnimationAsync( '', 'PLAYER_SLOT', sett );
	
		if ( parent.enableForced )	
		{ 
			fill_shortComboAttackAnims();
			ind = parent.forcedInd; 
			aSCtmp = aShortCombo[ ind ];
		}
		else
		{
			if ( aShortCombo.Size() <= 0 )
			{
				fill_shortComboAttackAnims();
			}
			
			ind = RandRange( aShortCombo.Size() );
			aSCtmp = aShortCombo[ ind ];
			aShortCombo.EraseFast( ind );
		}
		
		///
		AddBladesGetWaitTime( aSCtmp.first, wait, speed );
		actBehAttackBlades( aSCtmp.first, speed );
		Sleep( wait / thePlayer.GetAnimationTimeMultiplier() );
		///
		AddBladesGetWaitTime( aSCtmp.second, wait, speed );
		actBehAttackBlades( aSCtmp.second, speed );
		Sleep( wait / thePlayer.GetAnimationTimeMultiplier() );
		///
		DeactBehAttackBlades();
		bladesActionComplete();
		
		if ( theInput.IsActionPressed('LockAndGuard') )
		{
			if ( thePlayer.bLAxisReleased )
				thePlayer.ResetRawPlayerHeading();
			
			thePlayer.AddCounterTimeStamp(theGame.GetEngineTime());	
			thePlayer.SetGuarded(true);				
			thePlayer.OnPerformGuard();
		}
		
		//theGame.witcherLog.AddMessage("<font size=\"40\">" + "SHORT COMBO COMPLETE" + "</font>"  );
	}
	
	entry function bladesApproachDest()
	{
		var movementAdjustor						: CMovementAdjustor;
		var ticket 									: SMovementAdjustmentRequestTicket;
		var initpos, pos, newPos					: Vector;
		var sleep0, sleep1, sleep2, sleep0_0, stamp	: float;
		var slideDist, addOffset, distance, heading	: float;
		var idlePose								: name;
		var toCamera								: bool;
		var minDist									: float;
		var wait, speed, indAT						: float;
	
		approachActionComplete();
	
		if ( thePlayer.GetStaminaActionCost( ESAT_LightAttack ) > 0 )
		{
			thePlayer.PauseStaminaRegen( 'SpellsAddCombatAction' );
		}
	
		if ( !storm_temp )
		{
			storm_temp = (CEntityTemplate)LoadResourceAsync( 'storm_eye' );
		}
		
		parent.vanillaLspecial = false;
		parent.vanillaHspecial = false;
	
		create_bladesApproach_body_trails( true );
		create_bladesApproach_body_trails( false );
	
	
		bladesActionComplete();
	
		approachingAction = true;
		
		thePlayer.BlockAllActions( 'MagicSpellsAddCombat', true, actionBlockingExceptions );
	
		//parent.getActorTarget();
		
		if ( (CActor)thePlayer.GetDisplayTarget() )
		{
			parent.actorTarget = (CActor)thePlayer.GetDisplayTarget();	
		}

		
		if ( parent.actorTarget && parent.actorTarget.IsAlive() && parent.actorTarget.IsOnGround() /* && !theGame.GetInGameConfigWrapper().GetVarValue('magic_spells_main', 'cast_swordspells_to_camera') */ )
		{
			//theGame.witcherLog.AddMessage("to actor 1"  );
			toCamera = false;
			minDist = ((CMovingPhysicalAgentComponent)thePlayer.GetMovingAgentComponent()).GetCapsuleRadius()
							+	((CMovingPhysicalAgentComponent)parent.actorTarget.GetMovingAgentComponent()).GetCapsuleRadius();
		}
		else
		{
			//theGame.witcherLog.AddMessage("toCamera"  );
			toCamera = true;
		}
		
		sleep0_0 = 0.20;
		sleep0 = 1;
		//thePlayer.DetachBehavior( 'SpellsBladesAttack' );
		//Sleep(0.1);
		thePlayer.GetRootAnimatedComponent().PlaySlotAnimationAsync( '', 'PLAYER_SLOT', sett );
		/*
		if 		( thePlayer.GetCombatIdleStance() == 0.f ) 
				{	thePlayer.SetBehaviorVariable( 'AirCollisionSide', 0, true ); 	} 
		else 	{ 	thePlayer.SetBehaviorVariable( 'AirCollisionSide', 2, true );	}
		*/
		
		
		//thePlayer.SetBehaviorVariable( 'AirCollisionSide', 0, true );
		//thePlayer.RaiseForceEvent( 'AirCollision' ); 
		sett.blendIn = 0.2f;
		sett.blendOut = 0.5f;
		thePlayer.GetRootAnimatedComponent().PlaySlotAnimationAsync( 'man_geralt_sword_dodge_forward2_4m', 'PLAYER_SLOT', sett );
		
		if ( toCamera )
		{
			//theGame.witcherLog.AddMessage("toCamera 2"  );
			initpos = TraceFloor( thePlayer.GetWorldPosition() + theCamera.GetCameraDirection()*6 );
			/*if( !theGame.GetWorld().NavigationFindSafeSpot( initpos, 0.3, 0.3 , newPos ) )
			{
				theGame.GetWorld().NavigationFindSafeSpot( initpos, 0.3, 3 , newPos );
				initpos = newPos;
			}*/
			heading = VecHeading( theCamera.GetCameraDirection() );
		}
		/*
		movementAdjustor = thePlayer.GetMovingAgentComponent().GetMovementAdjustor();
		movementAdjustor.CancelAll();
		ticket = movementAdjustor.CreateNewRequest( 'Spells_blades_approach');
		movementAdjustor.MaxRotationAdjustmentSpeed( ticket, 10000 );
		if ( toCamera )
		{
			//theGame.witcherLog.AddMessage("toCamera 3"  );
			movementAdjustor.RotateTo( ticket, heading );
		}
		else
		{
			//theGame.witcherLog.AddMessage("to actor 3"  );
			movementAdjustor.RotateTowards( ticket, parent.actorTarget );
		}
		*/
		//Sleep( 0.1 / thePlayer.GetAnimationTimeMultiplier() );
		
		//Sleep( sleep0_0 / thePlayer.GetAnimationTimeMultiplier() );
		thePlayer.GetRootAnimatedComponent().SetUseExtractedMotion(false);
		///
		thePlayer.EnableCharacterCollisions(false);
		parent.collDisabled = true;
		thePlayer.SetImmortalityMode( AIM_Invulnerable, AIC_Combat );
		thePlayer.SetCanPlayHitAnim(false);
		thePlayer.AddBuffImmunity_AllNegative('vigilAddCOmbatInv', false);
		parent.invulnerable = true;
		
		thePlayer.PlayEffect('him_smoke_new_roll');
		
		theGame.GetEntityByTag( 'bladesApproach_body_trails' ).SoundEvent("magic_ciri_appear");
		///

		if ( toCamera )
		{
			//theGame.witcherLog.AddMessage("toCamera 4"  );
			stamp = theGame.GetEngineTimeAsSeconds();
			while( ( stamp + sleep0 ) >= theGame.GetEngineTimeAsSeconds() )
			{
				movementAdjustor = thePlayer.GetMovingAgentComponent().GetMovementAdjustor();
				ticket = movementAdjustor.CreateNewRequest( 'Spells_blades_approach');
				movementAdjustor.MaxRotationAdjustmentSpeed( ticket, 500 );
				movementAdjustor.MaxLocationAdjustmentSpeed( ticket, 20 );
				movementAdjustor.AdjustLocationVertically( ticket, true );
				movementAdjustor.RotateTo( ticket, theCamera.GetCameraHeading() );
				movementAdjustor.SlideTo( ticket, TraceFloor ( thePlayer.GetWorldPosition() + theCamera.GetCameraDirection() ) );
				
				Sleep( 0.01 );
			}
		}
		else
		{
			//theGame.witcherLog.AddMessage("to actor 4"  );
			/*
			while( VecDistance( parent.actorTarget.GetWorldPosition(), thePlayer.GetWorldPosition() ) > minDist + 1 && parent.actorTarget.IsAlive() && parent.actorTarget.IsOnGround() )
			{
				movementAdjustor = thePlayer.GetMovingAgentComponent().GetMovementAdjustor();
				ticket = movementAdjustor.CreateNewRequest( 'Spells_blades_approach');
				movementAdjustor.MaxRotationAdjustmentSpeed( ticket, 500 );
				movementAdjustor.MaxLocationAdjustmentSpeed( ticket, 20 );
				movementAdjustor.RotateTowards( ticket, parent.actorTarget );
				movementAdjustor.SlideTowards( ticket, parent.actorTarget, minDist, minDist );
				
				Sleep( 0.01 );
			}
			*/
			
			movementAdjustor = thePlayer.GetMovingAgentComponent().GetMovementAdjustor();
			movementAdjustor.CancelAll();
			ticket = movementAdjustor.CreateNewRequest( 'Spells_blades_approach');
			movementAdjustor.AdjustmentDuration( ticket, 0.5 / thePlayer.GetAnimationTimeMultiplier() );
			movementAdjustor.AdjustLocationVertically( ticket, true );
			movementAdjustor.RotateTowards( ticket, parent.actorTarget );
			movementAdjustor.SlideTowards( ticket, parent.actorTarget, minDist, minDist );
			Sleep( 0.5 / thePlayer.GetAnimationTimeMultiplier() );
		}
		
		/*
		sett.blendIn = 0.1;
		sett.blendOut = 1;
		if ( thePlayer.GetCombatIdleStance() == 0.f ) { idlePose = 'man_geralt_sword_alert_idle_left'; } else { idlePose = 'man_geralt_sword_alert_idle_right'; }
		thePlayer.GetRootAnimatedComponent().PlaySlotAnimationAsync( idlePose, 'PLAYER_SLOT', sett );
		
		Sleep( 0.15 / thePlayer.GetAnimationTimeMultiplier() );
		thePlayer.GetRootAnimatedComponent().PlaySlotAnimationAsync( '', 'PLAYER_SLOT', sett );
		*/
		approachActionComplete();
		
		if ( theInput.IsActionPressed('LockAndGuard') )
		{
			if ( thePlayer.bLAxisReleased )
				thePlayer.ResetRawPlayerHeading();
			
			thePlayer.AddCounterTimeStamp(theGame.GetEngineTime());	
			thePlayer.SetGuarded(true);				
			thePlayer.OnPerformGuard();
			
			approachingAction = false;
		}
		else if ( !parent.checkForFinisher() )
		{
			parent.animType = ATS_ChargedAttackBlades;
		
			parent.r_blade.PlayEffect('appear_blink_hit');
			parent.l_blade.PlayEffect('appear_blink_hit');
			parent.r_bladeA.PlayEffect('appear_blink_hit');
			parent.l_bladeA.PlayEffect('appear_blink_hit');
			parent.AddTimer('playBlinkHitBlades', 0.025, true );
		
			GetMagicVigil().set_is_in_custom_anim( true );
			GetMagicVigil().set_can_interrupt( true );

			parent.MCombatRegisterAddListeners();
			theInput.RegisterListener( GetMagicVigil(),						'OnLockAndGuardSpells', 				'LockAndGuard' );
			
			thePlayer.GetRootAnimatedComponent().PlaySlotAnimationAsync( '', 'PLAYER_SLOT', sett );
			
			///
			parent.slidingTo = false;
			if ( parent.actorTarget && parent.actorTarget.IsAlive() && !theGame.GetInGameConfigWrapper().GetVarValue('magic_spells_main', 'cast_swordspells_to_camera') )
			{
				parent.towardsTarget = true;
			}
			else
			{
				parent.towardsTarget = false;
			}
			parent.AddTimer('rotation_sliding_function', 0.0001, true );
			///
			
			if ( RandF()>0.5 ) { indAT = 12; } else { indAT = 14; }
			AddBladesGetWaitTime( indAT, wait, speed );
			actBehAttackBlades( indAT, speed );
			Sleep( wait / thePlayer.GetAnimationTimeMultiplier() );
			
			approachActionComplete();
			DeactBehAttackBlades();
			bladesActionComplete();
		}
		
	}
	private function create_bladesApproach_body_trails( start : bool )	
	{
		var i 					: int;
		var effect_entity 		: CEntity;
		var bonenames			: array< name >;

		bonenames.Clear();
		bonenames.PushBack( 'head' );	
		bonenames.PushBack( 'l_foot' );	
		bonenames.PushBack( 'r_foot' );	
		bonenames.PushBack( 'r_bicep2' );	
		bonenames.PushBack( 'l_bicep2' );	
		bonenames.PushBack( 'r_forearm' );	
		bonenames.PushBack( 'l_forearm' );	
		bonenames.PushBack( 'r_kneeRoll' );	
		bonenames.PushBack( 'l_kneeRoll' );	
		bonenames.PushBack( 'pelvis' );	
		bonenames.PushBack( 'torso3' );	
		
		for( i = 0; i < bonenames.Size(); i += 1 )
		{
			effect_entity = GetMagicVigil().CreateFXEntityAtBoneSpellsGl( storm_temp, bonenames[i], start );
			effect_entity.PlayEffect('trails2');
			effect_entity.AddTag('bladesApproach_body_trails');
		}
	}
	function approachActionComplete()
	{
		var movementAdjustor						: CMovementAdjustor;
		var ticket 									: SMovementAdjustmentRequestTicket;
		var ents_destroy							: array<CEntity>;
		
		thePlayer.GetRootAnimatedComponent().SetUseExtractedMotion(true);
		
		//thePlayer.RaiseForceEvent( 'Slide_ToIdle' );
		
		thePlayer.BlockAllActions( 'MagicSpellsAddCombat', false );
		
		thePlayer.EnableCharacterCollisions(true);
		parent.collDisabled = false;
		thePlayer.SetImmortalityMode( AIM_None, AIC_Combat );	
		thePlayer.SetCanPlayHitAnim(true);
		thePlayer.RemoveBuffImmunity_AllNegative('vigilAddCOmbatInv');
		parent.invulnerable = false;
		
		movementAdjustor = thePlayer.GetMovingAgentComponent().GetMovementAdjustor();
		movementAdjustor.CancelAll();
		
		thePlayer.DestroyEffect('him_smoke_new_roll');
		
		theGame.GetEntitiesByTag('bladesApproach_body_trails', ents_destroy );
		for( i=0; i<ents_destroy.Size(); i+=1 )
		{
			ents_destroy[i].RemoveTag('bladesApproach_body_trails');
			ents_destroy[i].BreakAttachment();
			ents_destroy[i].StopAllEffects();
			ents_destroy[i].DestroyAfter(3);
		}
		//theGame.witcherLog.AddMessage("<font size=\"40\">" + "approachActionComplete " + "</font>"  );
	}
	
	entry function bladesComboAnim()
	{
		var attackStamp, idleWaitStamp			: float;
		var idlePose							: name;
		var wait, blend, speed					: float;
		var indC1, indC2						: float;
	
		if ( approachingAction )
		{
			approachActionComplete();
		}
		
		parent.bladesInterruptedBySp = false;
		
		if ( thePlayer.GetStaminaActionCost( ESAT_LightAttack ) > 0 )
		{
			thePlayer.PauseStaminaRegen( 'SpellsAddCombatAction' );
		}
	
		//Spells_drain_stamina_custom( parent.staminaCostSp, 0.5 );
	
		parent.vanillaLspecial = false;
		parent.vanillaHspecial = false;
	
		parent.animType = ATS_ComboBlades;
		
		attachBladesCombo();
		
		parent.r_blade.PlayEffect('appear_blink_hit');
		parent.l_blade.PlayEffect('appear_blink_hit');
		parent.r_bladeA.PlayEffect('appear_blink_hit');
		parent.l_bladeA.PlayEffect('appear_blink_hit');
		parent.AddTimer('playBlinkHitBlades', 0.025, true );
	
		parent.bladeAttack = true;
	
		parent.r_blade.PlayEffect('second_eff');
		parent.l_blade.PlayEffect('second_eff');
		parent.r_bladeA.PlayEffect('second_eff');
		parent.l_bladeA.PlayEffect('second_eff');
	
		parent.getActorTarget();
	
		///
		parent.slidingTo = false;
		if ( parent.actorTarget && parent.actorTarget.IsAlive() && !theGame.GetInGameConfigWrapper().GetVarValue('magic_spells_main', 'cast_swordspells_to_camera') )
		{
			parent.towardsTarget = true;
		}
		else
		{
			parent.towardsTarget = false;
		}
		parent.AddTimer('rotation_sliding_function', 0.0001, true );
		///
		
		GetMagicVigil().set_is_in_custom_anim( true );
		GetMagicVigil().set_can_interrupt( true );

		parent.MCombatRegisterAddListeners();
		theInput.RegisterListener( GetMagicVigil(),						'OnLockAndGuardSpells', 				'LockAndGuard' );
	
		thePlayer.BlockAllActions( 'MagicSpellsAddCombat', true, actionBlockingExceptions );
		
		thePlayer.GetRootAnimatedComponent().PlaySlotAnimationAsync( '', 'PLAYER_SLOT', sett );
	
		/*
		parent.comboBladesInd1 = 26;
		parent.comboBladesInd2 = 12;
		parent.comboBladesInd3 = 0;
		*/
		if ( RandF()<0.5 )	{ indC1 = 26; indC2 = 27; }
		else				{ indC1 = 27; indC2 = 26; }
		
		///
		AddBladesGetWaitTime( indC1, wait, speed );
		actBehAttackBlades( indC1, speed );
		Sleep( wait / thePlayer.GetAnimationTimeMultiplier() );
		///
		AddBladesGetWaitTime( indC2, wait, speed );
		actBehAttackBlades( indC2, speed );
		Sleep( wait / thePlayer.GetAnimationTimeMultiplier() );
		///
		DeactBehAttackBlades();
		bladesActionComplete();
		///
		
		if ( theInput.IsActionPressed('LockAndGuard') )
		{
			if ( thePlayer.bLAxisReleased )
				thePlayer.ResetRawPlayerHeading();
			
			thePlayer.AddCounterTimeStamp(theGame.GetEngineTime());	
			thePlayer.SetGuarded(true);				
			thePlayer.OnPerformGuard();
		}
		
		//theGame.witcherLog.AddMessage("<font size=\"40\">" + "BLADES ATTACK COMPLETE" + "</font>"  );
	}
	function attachBladesCombo()
	{
		euler_attach.Roll = 0;
		euler_attach.Pitch = 0;
		euler_attach.Yaw = 0;
		vector_attach.X = 0;
		vector_attach.Y = 0;
		vector_attach.Z = 1;
		parent.r_blade.BreakAttachment();
		parent.r_blade.CreateAttachment( thePlayer, 'r_weapon', vector_attach, euler_attach );
		
		parent.r_bladeA.BreakAttachment();
		parent.r_bladeA.CreateAttachment( thePlayer, 'r_weapon', vector_attach, euler_attach );

		
		euler_attach.Roll = 180;
		euler_attach.Pitch = 0;
		euler_attach.Yaw = 0;
		vector_attach.X = 0;
		vector_attach.Y = 0;
		vector_attach.Z = 0.6;
		parent.l_blade.BreakAttachment();
		parent.l_blade.CreateAttachment( thePlayer, 'r_weapon', vector_attach, euler_attach );
		
		parent.l_bladeA.BreakAttachment();
		parent.l_bladeA.CreateAttachment( thePlayer, 'r_weapon', vector_attach, euler_attach );
	}
	
	entry function doSpecialBladesSweep()
	{
		var wait, speed				: float;
	
		if ( thePlayer.GetStaminaActionCost( ESAT_LightAttack ) > 0 )
		{
			thePlayer.PauseStaminaRegen( 'SpellsAddCombatAction' );
		}
	
		parent.getActorTarget();
		
		parent.animType = ATS_SweepBlades;
		
		parent.slidingTo = false;
		if ( parent.actorTarget && parent.actorTarget.IsAlive() && !theGame.GetInGameConfigWrapper().GetVarValue('magic_spells_main', 'cast_swordspells_to_camera') )
		{
			parent.towardsTarget = true;
		}
		else
		{
			parent.towardsTarget = false;
		}
		parent.AddTimer('rotation_sliding_function', 0.0001, true );
		
		parent.r_blade.PlayEffect('appear_blink_hit');
		parent.l_blade.PlayEffect('appear_blink_hit');
		parent.r_bladeA.PlayEffect('appear_blink_hit');
		parent.l_bladeA.PlayEffect('appear_blink_hit');
		parent.AddTimer('playBlinkHitBlades', 0.025, true );
		
		Spells_drain_stamina_custom( parent.staminaCostSp, 0.5 );
		
		parent.bladeAttack = true;
		
		sett.blendIn = 0.5f;
		sett.blendOut = 0.5f;
	
		parent.vanillaLspecial = false;
		parent.vanillaHspecial = false;
	
		GetMagicVigil().set_is_in_custom_anim( true );
	
		thePlayer.BlockAllActions( 'MagicSpellsAddCombat', true, actionBlockingExceptions );
		
		thePlayer.GetRootAnimatedComponent().PlaySlotAnimationAsync( '', 'PLAYER_SLOT', sett );
	
		AddBladesGetWaitTime( 13, wait, speed );
		actBehAttackBlades( 13, speed );
		Sleep( wait / thePlayer.GetAnimationTimeMultiplier() );
		
		DeactBehAttackBlades();
		bladesActionComplete();
	}
	
	
	latent function actBehAttackBlades( ind : float, speed : float )
	{
		thePlayer.DetachBehavior( 'SpellsBladesAttack' );
		thePlayer.AttachBehaviorSync( 'SpellsBladesAttack' );
		thePlayer.SetBehaviorVariable( 'AttackType', ind, true );
		thePlayer.SetBehaviorVariable( 'signType', speed );
		thePlayer.RaiseForceEvent( 'Attack' );
		parent.bladesBehavior = true;
	}
	latent function DeactBehAttackBlades()
	{
		var idlePose : name;
		
		parent.RemoveTimer( 'rotation_sliding_function' );
		
		checkQueuedButton();
		
		if ( thePlayer.GetCombatIdleStance() == 0.f ) { idlePose = 'man_geralt_sword_alert_idle_left'; } else { idlePose = 'man_geralt_sword_alert_idle_right'; }
		
		sett.blendIn = 0.2;
		sett.blendOut = 1;
		thePlayer.GetRootAnimatedComponent().PlaySlotAnimationAsync( idlePose, 'PLAYER_SLOT', sett );
		
		thePlayer.DetachBehavior( 'SpellsBladesAttack' );
		parent.bladesBehavior = false;
		
		sett.blendIn = 0.3;
		thePlayer.GetRootAnimatedComponent().PlaySlotAnimationAsync( idlePose, 'PLAYER_SLOT', sett );
		
		thePlayer.BlockAllActions( 'MagicSpellsAddCombat', false );
		
		if ( !parent.bladesInterruptedBySp )
		{
			Sleep( 0.05	/ thePlayer.GetAnimationTimeMultiplier() );
		}
		else
		{
			Sleep( 0.3 / thePlayer.GetAnimationTimeMultiplier() );
		}
		parent.bladesInterruptedBySp = false;
		thePlayer.GetRootAnimatedComponent().PlaySlotAnimationAsync( '', 'PLAYER_SLOT', sett );
		
		parent.bladeAttack = false;
		
		checkQueuedButton();
	}
	function checkQueuedButton()
	{
		if ( parent.queuedbutton != 'None' && !thePlayer.IsDoingSpecialAttack( false ) && !thePlayer.IsDoingSpecialAttack( true ) 
			&& !theInput.IsActionPressed('LockAndGuard')
			&& parent.animType != ATS_SweepBlades && parent.animType != ATS_ComboBlades && parent.animType != ATS_ChargedAttackBlades
			&& parent.canAttackInternal( parent.animType )
			)
		{
			parent.bladeAttack = false;
			if ( parent.queuedbutton == 'la' 	)		{ parent.queuedbutton = 'None';	OnEventMCombatLightAttack(); 		}
			else
			if ( parent.queuedbutton == 'laDT' 	)		{ parent.queuedbutton = 'None';	OnEventMCombatLightAttackDtap(); 	}
			else
			if ( parent.queuedbutton == 'laDTC' )		{ parent.queuedbutton = 'None';	OnEventMCombatLightAttackDtapC(); 	}
			else
			if ( parent.queuedbutton == 'ha' 	)		{ parent.queuedbutton = 'None';	OnEventMCombatHeavyAttack(); 		}
			else
			if ( parent.queuedbutton == 'haDT' 	)		{ parent.queuedbutton = 'None';	OnEventMCombatHeavyAttackDtap(); 	}
		}
	}
	
	event OnLeaveState( nextStateName : name )
	{
		parent.bladesInterruptedBySp = false;
		thePlayer.ResumeStaminaRegen( 'SpellsAddCombatAction' );
	
		parent.vanillaLspecial = false;
		parent.vanillaHspecial = false;
	
		parent.animType = ATS_None;
	
		FactsAdd("vigil_addCombat_blades_deactivated",,1);
	
		GetMagicEffectLeft().StopEffect( 'd_blades_effect_l' );
		GetMagicEffectRight().StopEffect( 'd_blades_effect_l' );
	
		thePlayer.DetachBehavior( 'SpellsBladesAttack' );
		parent.bladesBehavior = false;
		bladesActionComplete();
		//approachActionComplete();
	
		parent.active = false;
		
		parent.bladesAttachedToHands = false;
		
		parent.RemoveTimer( 'rotation_sliding_function' );
		
		parent.MCombatUnregisterListeners();
		
		///////////
		parent.canPerformAttack = true;
		
		if ( parent.collDisabled ) 
		{
			thePlayer.EnableCharacterCollisions(true);
			parent.collDisabled = false;
		}
		if ( parent.invulnerable ) 
		{
			thePlayer.SetImmortalityMode( AIM_None, AIC_Combat );	
			thePlayer.SetCanPlayHitAnim(true);
			thePlayer.RemoveBuffImmunity_AllNegative('vigilAddCOmbatInv');
			parent.invulnerable = false;
		}
		
		thePlayer.GetInventory().GetItemEntityUnsafe(thePlayer.GetInventory().GetItemFromSlot('r_weapon')).SetHideInGame( false );
		
		parent.r_blade.DestroyAllEffects();
		parent.l_blade.DestroyAllEffects();
		parent.r_bladeA.DestroyAllEffects();
		parent.l_bladeA.DestroyAllEffects();
		
		parent.r_blade.PlayEffect('appear_blink');
		parent.l_blade.PlayEffect('appear_blink');
		parent.r_blade.SoundEvent("sign_aard_warmup");
		parent.l_blade.SoundEvent("sign_aard_warmup");
		
		parent.r_blade.DestroyAfter(0.1);
		parent.r_bladeA.DestroyAfter(0.1);
		r_anchor.DestroyAfter(0.1);
		parent.l_blade.DestroyAfter(0.1);
		parent.l_bladeA.DestroyAfter(0.1);
		l_anchor.DestroyAfter(0.1);
		
		//theGame.witcherLog.AddMessage("<font size=\"40\">" + "BLADES LEFT, NEXT = " + nextStateName + "</font>"  );
	}
	
	function AddBladesGetWaitTime( ind : float, out wait : float, out speed : float )
	{
		var tmpWait, tmpSpeed, angle			: float;
		
		switch ( ind )	
		{
			case 0	: 	{ wait = 0.50; speed = 0.65; angle = 40; 	} 	break;			//	attack_heavy_01_addC					right uppercut
			case 1	: 	{ wait = 0.80; speed = 0.90; angle = 40;	} 	break;			//	attack_heavy_01_addC					double down
			case 2	: 	{ wait = 0.56; speed = 0.90; angle = 40;	} 	break;			//	attack_heavy_02_addC					left slash
			case 3	: 	{ wait = 0.77; speed = 0.85; angle = 40;	} 	break;			//	attack_heavy_02_addC					double up
			case 4	: 	{ wait = 0.65; speed = 0.90; angle = 150;	}	break;			//	attack_combo_03_addC					right spin slash
			case 5	: 	{ wait = 0.60; speed = 0.80; angle = 40;	}	break;			//	attack_combo_03_addC					right thrust
			case 6	: 	{ wait = 0.54; speed = 0.90; angle = 150;	}	break;			//	attack_combo_03_addC					left slash
			case 7	: 	{ wait = 0.56; speed = 0.75; angle = 150;	}	break;			//	attack_combo_03_addC					right slash
			case 8	: 	{ wait = 0.50; speed = 0.75; angle = 40;	}	break;			//	attack_combo_01_addC					left uppercut
			case 9	: 	{ wait = 0.50; speed = 0.75; angle = 150;	}	break;			//	attack_combo_01_addC					right slash
			case 10	: 	{ wait = 0.60; speed = 0.80; angle = 40;	}	break;			//	attack_combo_01_addC					left thrust
			case 11	: 	{ wait = 0.60; speed = 0.80; angle = 40;	}	break;			//	attack_combo_02_addC					double down
			case 12	: 	{ wait = 0.60; speed = 1.00; angle = 360;	}	break;			//	attack_combo_02_addC					double slash 180 turn 	2xhits	
			case 13	: 	{ wait = 0.65; speed = 0.70; angle = 360;	}	break;			//	attack_combo_02_addC					double slash spread
			case 14	: 	{ wait = 0.70; speed = 1.00; angle = 360;	}	break;			//	attack_light_01_addC					double slash 180 turn		2xhits
			case 15	: 	{ wait = 1.30; speed = 0.85; angle = 40;	}	break;			//	attack_light_02_addC					combo
			case 16	: 	{ wait = 1.20; speed = 0.85; angle = 180;	}	break;			//	attack_light_03_addC					combo
			case 17	: 	{ wait = 0.90; speed = 0.80; angle = 40;	}	break;			//	attack_counter_close_addC				right uppercut strong
			case 18	: 	{ wait = 0.60; speed = 0.80; angle = 120;	}	break;			//	attack_counter_medium_addC				right slash forward
			case 19	: 	{ wait = 0.70; speed = 0.90; angle = 40;	}	break;			//	attack_heavy_single_01_addC				right down strong
			case 20	: 	{ wait = 0.60; speed = 0.90; angle = 40;	}	break;			//	attack_heavy_single_02_addC				right down strong
			case 21	: 	{ wait = 0.80; speed = 1.00; angle = 360;	}	break;			//	attack_heavy_single_03_addC				right spin strong
			case 22	: 	{ wait = 0.60; speed = 0.70; angle = 40;	}	break;			//	attack_special_dash_close_addC			right slash forward
			case 23	: 	{ wait = 0.82; speed = 1.00; angle = 40;	}	break;			//	attack_special_dash_medium_01_addC		double down jump
			case 24	: 	{ wait = 0.80; speed = 1.00; angle = 40;	}	break;			//	attack_special_dash_medium_02_addC		right down half jump
			case 25	: 	{ wait = 0.60; speed = 0.70; angle = 40;	}	break;			//	attack_special_strong_uppercut_addC		left uppercut
			case 26	: 	{ wait = 1.50; speed = 1.20; angle = 360;	}	break;			//	man_mage_melee_attack_03_addCSpells		combo
			case 27	: 	{ wait = 1.50; speed = 1.20; angle = 360;	}	break;			//	man_mage_melee_attack_04_addCSpells		combo
			case 28	: 	{ wait = 0.60; speed = 0.70; angle = 90;	}	break;			//	attack_light_02_addC					left slash
		}
		
		parent.bladesAttAngles = angle;
		
		tmpWait = StringToFloat( theGame.GetInGameConfigWrapper().GetVarValue( 'magic_spells_main', 'endAttack' ) );
		tmpSpeed = StringToFloat( theGame.GetInGameConfigWrapper().GetVarValue( 'magic_spells_main', 'blendAnimGER' ) );
		
		if ( tmpWait 	!= 0 ) 	{ wait 	= tmpWait; 	}
		if ( tmpSpeed 	!= 0 ) 	{ speed = tmpSpeed; }
		
	}
}






















class SpellsSpearThrow extends W3AdvancedProjectile
{
	var boneName 					: name;
	var actorVictim					: CActor;
	var dmg_action                  : W3DamageAction;
	var victimsand					: CNewNPC;	
	var entities 					: array< CGameplayEntity >;
	var i	 						: int;
	var lastCollisionFxPos 			: Vector;
	var spellpower 					: SAbilityAttributeValue;
	var damage						: Float;
	var ent 						: CEntity;
	var victims						: array<CGameplayEntity>;
	var spellpower_final			: float;
	var comp						: CMeshComponent;
	var rot 						: EulerAngles;
	var rotg 						: EulerAngles;
	var x,y,z			            : float;
	var res 						: bool;
	var stopped						: bool;

	event OnSpawned( spawnData : SEntitySpawnData )
	{
		x = 1.5;
		y = 1;
		z = 1.5;
	}
	
	event OnProjectileInit()
	{
		if ( HasTag('spells_from_sign') )
		{
			spellpower_final = GetMagicVigil().get_magic_spellpower();
			//theGame.witcherLog.AddMessage("SPELL POWER = " + (string)spellpower_final + "HAS TAG" + (string)HasTag('spells_from_sign') );
		}
		else
		{
			spellpower_final = get_spellpower_spells( true );
			//theGame.witcherLog.AddMessage("SPELL POWER = " + (string)spellpower_final );
		}
		
		GetMagicVigil().set_magic_spellpower( spellpower_final );
		
		comp = (CMeshComponent)this.GetComponentByClassName('CMeshComponent');
		//comp.SetScale( Vector( x, y, z ) );
		rot = comp.GetLocalRotation();
		rot.Roll += 90;
		rot.Pitch -= 15;
		rot.Yaw += 90;
		comp.SetRotation( rot );
		
		SoundEvent("monster_golem_dao_cmb_swoosh_heavy");
		
		PlayEffect('appear_blink_hit2');
		AddTimer('effect2', 0.05, true );
		PlayEffect('theta_blade_trail');
		AddTimer('effect3', 0.5, true );
		
		AddTimer('check_attachment', 0.01, true );
	}
	
	timer function check_attachment( dt : float , id : int)
	{
		if ( stopped && !res )
		{
			//theGame.witcherLog.AddMessage("<font size=\"40\">" + "FORCE DESTROY" + "</font>"  );
			AddTimer('destroy_proj', 0 );
		}
	}
	
	timer function effect1( dt : float , id : int)
	{
		PlayEffect('appear_blink_hit');
	}
	timer function effect2( dt : float , id : int)
	{
		PlayEffect('appear_blink_hit2');
	}
	timer function effect3( dt : float , id : int)
	{
		PlayEffect('theta_blade_trail');
	}
	
	timer function destroy_proj( dt : float , optional id : int)
	{
		RemoveTimers();
		PlayEffect('magic_disappear');
		DestroyAfter(0.4);
	}
	
	timer function safe_destroy( dt : float , id : int)
	{
		RemoveTimers();
		PlayEffect('magic_disappear');
		DestroyAfter(0.4);
	}
	
	event OnDestroyed()
	{
	}
	
	
	function DealDamageToVictimProj( victim : CGameplayEntity, eff : EEffectType, crit : bool )
	{
		var attAction							: W3Action_Attack;
		var victimtarget						: CActor;
		
		victimtarget = (CActor)victim;
		if ( victimtarget && victimtarget != thePlayer && spells_checkAttitude( victimtarget ) && victimtarget.IsAlive() ) 
		{
			((CActor)victim).AddAbility( 'DisableFinishers', true );
			//((CActor)victim).AddAbility( 'DisableDismemberment', true );
		
			attAction = new W3Action_Attack in theGame.damageMgr;
			attAction.Init( (CGameplayEntity)caster, victim, thePlayer, thePlayer.GetInventory().GetItemFromSlot( 'r_weapon' ), 
			theGame.params.ATTACK_NAME_HEAVY, caster.GetName(), EHRT_None, false, false, theGame.params.ATTACK_NAME_HEAVY, AST_NotSet, ASD_NotSet, true, false, false, false, , , , , );
			
			attAction.SetSoundAttackType( 'wpn_slice' );
			
			attAction.AddEffectInfo( eff, 3 );
			attAction.SetIgnoreArmor( true );
			
			if ( crit )
			{
				this.SoundEvent("cmb_play_ger_stab_in");
				attAction.SetCriticalHit();
				
				attAction.AddDamage(theGame.params.DAMAGE_NAME_DIRECT, attAction.GetDamageValueTotal() );
			}
			
			theGame.damageMgr.ProcessAction( attAction );	
	
			if( !((CActor)victim).IsAlive() )
			{
				//theGame.witcherLog.AddMessage("<font size=\"40\">" + "Killed" + "</font>"  );
			}
			
			if ( ( (CNewNPC)victim).IsShielded( NULL ) )
			{
				( (CNewNPC)victim).ProcessShieldDestruction();
			}
	
			delete attAction;
			
			((CActor)victim).RemoveAbility( 'DisableFinishers' );
			//((CActor)victim).RemoveAbility( 'DisableDismemberment' );
			
			this.SoundEvent("cmb_wildhunt_boss_weapon_swoosh");
			
			collidedEntities.PushBack(victim);
		}
	}
	
	
	event OnProjectileCollision( pos, normal : Vector, collidingComponent : CComponent, hitCollisionsGroups : array< name >, actorIndex : int, shapeIndex : int )
	{
		var meshComponent		: CMeshComponent;
		var arrowHitPos			: Vector;
		var arrowSize			: Vector;
		var boundingBox			: Box;
		var rotMat				: Matrix;
		var boneRotation 		: EulerAngles;
		var bonePosition 		: Vector;
		var effType				: EEffectType;
		var crit				: bool;
		
		if(collidingComponent)
			victim = (CGameplayEntity)collidingComponent.GetEntity();
		
		if( collidingComponent && !hitCollisionsGroups.Contains( 'Static' ) )
		{	
			
			
			if ( victim && !collidedEntities.Contains(victim) && victim != thePlayer && spells_checkAttitude( (CActor)victim ) && victim.IsAlive())
			{
				actorVictim = (CActor)victim;
				
				collidedEntities.PushBack(victim);
				
				if ( hitCollisionsGroups.Contains( 'Ragdoll' ) )
				{
					if ( actorVictim )
					{
						if ( check_for_disarming2_spells( actorIndex, actorVictim) )
						{
							actorVictim.DropItemFromSlot( 'r_weapon', true );
						}
					}
				
					boneName = ((CMovingPhysicalAgentComponent)actorVictim.GetMovingAgentComponent()).GetRagdollBoneName(actorIndex);
					
					if ( ( StrContains( StrLower( NameToString( boneName ) ), "torso" ) || StrContains( StrLower( NameToString( boneName ) ), "pelvis" ) ) )
					{
						arrowHitPos = pos;
						arrowHitPos -= RotForward(  this.GetWorldRotation() ) * 0.5f; 
						
						stopped = true;
						RemoveTimer('effect1');
						RemoveTimer('effect2');
						RemoveTimer('effect3');
						StopProjectile();
						AddTimer('destroy_proj', 3);
					
						//actorVictim.GetBoneWorldPositionAndRotationByIndex( actorVictim.GetBoneIndex( boneName ), bonePosition, boneRotation );
						res = this.CreateAttachmentAtBoneWS(actorVictim, boneName, arrowHitPos, this.GetWorldRotation());
						
						if ( !actorVictim.HasBuff( EET_Knockdown ) && !actorVictim.HasBuff( EET_HeavyKnockdown ) 
								&& !actorVictim.GetIsRecoveringFromKnockdown() && !actorVictim.HasBuff( EET_Ragdoll ) )
						{
							effType = EET_Knockdown;
						}
						
						crit = true;
					}
					else
					{
						if ( !actorVictim.HasBuff( EET_Knockdown ) && !actorVictim.HasBuff( EET_HeavyKnockdown ) 
								&& !actorVictim.GetIsRecoveringFromKnockdown() && !actorVictim.HasBuff( EET_Ragdoll ) )
						{
							effType = EET_LongStagger;
						}
						crit = false;
					}
				}
				
				DealDamageToVictimProj( victim, effType, crit );
			}
		}
		else
		if ( ( hitCollisionsGroups.Contains( 'Terrain' ) || hitCollisionsGroups.Contains( 'Static' ) || hitCollisionsGroups.Contains( 'Foliage' ) ) && !stopped )
		{
			RemoveTimer('effect1');
			RemoveTimer('effect2');
			RemoveTimer('effect3');
			StopProjectile();
			AddTimer('destroy_proj', 3);
			
			this.SoundEvent("cmb_arrow_impact_dirt");
			
			arrowHitPos = pos;
			meshComponent = (CMeshComponent)GetComponentByClassName('CMeshComponent');
			if( meshComponent )
			{
				boundingBox = meshComponent.GetBoundingBox();
				arrowSize = boundingBox.Max - boundingBox.Min;
				//arrowHitPos -= RotForward(  this.GetWorldRotation() ) * arrowSize.X * 0.7f; 
			}
			Teleport( arrowHitPos );
			
			res = true;
		}	
		else 
		{
			return false;
		}
	}
}



class SpellsSpearMine extends CGameplayEntity 
{	
	var ent : CEntity;
	var movementAdjustor 														: CMovementAdjustor;
	var ticket 			 														: SMovementAdjustmentRequestTicket;	
	var effectent,effectent1													: CEntity;
	var time 																	: float;
	var dmg_action                                                              : W3DamageAction;
	var damage                                                                  : Float;
	var spellpower 																: SAbilityAttributeValue;
	var victim																	: CNewNPC;	
	var entities 																: array< CGameplayEntity >;
	var randenemy, i 															: int;
	var rot 																	: EulerAngles;
	
	event OnSpawned( spawnData : SEntitySpawnData )
	{
		if ( !theSound.SoundIsBankLoaded("monster_dracolizard.bnk") )
		{
			theSound.SoundLoadBank( "monster_dracolizard.bnk", true );
		}
		if ( !theSound.SoundIsBankLoaded("magic_yennefer.bnk") )
		{	
			theSound.SoundLoadBank( "magic_yennefer.bnk", true );	
		}
	
		//AddTimer('safeDestroy', 2, true);
		PlayEffect('marker');
	}
    timer function safeDestroy(deltaTime : float, id : int) 
	{
		Destroy();
	}
	
    timer function completeDestroy(deltaTime : float, id : int) 
	{	
		StopAllEffects();
		DestroyAfter(1);
	}
	
	function startMine()
	{
		//RemoveTimer('safeDestroy');
		AddTimer('firemine_check_targets', 0.01, true);
	}
	
	event OnDestroyed()
	{
		this.RemoveTimer('deal_damage_firemine');
	}

    timer function firemine_check_targets(deltaTime : float, id : int) 
	{
		entities.Clear();
		FindGameplayEntitiesInRange( entities, this, 1.5, 100, , FLAG_OnlyAliveActors+FLAG_ExcludePlayer );
		
		for( i=entities.Size()-1; i>=0; i-=1)
		//for( i=0; i<actors.Size(); i+=1 )
		{	
			if ( !spells_checkAttitude( (CActor)entities[i] ) )
			{
				entities.EraseFast( i );
			}
		}
		
		if ( entities.Size() > 0 )
		{
			//SoundEvent('magic_yennefer_q310_spell_02');
		
			RemoveTimer('firemine_check_targets');
			RemoveTimer('completeDestroy');
			AddTimer('deal_damage_firemine', 0.75);
			StopEffect('marker');
			PlayEffect('pre2');
			DestroyAfter(10);
		}
	}
	
	timer function deal_damage_firemine( deltaTime : float , id : int)
	{
		DestroyEffect('pre2');
		PlayEffect('explode');
		SoundEvent("monster_dracolizard_combat_fireball_hit");
		SoundEvent("sign_igni_charge_begin");
		SoundEvent("sign_igni_charge_begin");
	
		entities.Clear();
		//FindGameplayEntitiesInRange( entities, this, 5, 100, , FLAG_Attitude_Hostile+FLAG_OnlyAliveActors+FLAG_ExcludePlayer );
		FindGameplayEntitiesInCylinder( entities, GetWorldPosition(), 5, 5, 100, , FLAG_OnlyAliveActors+FLAG_ExcludePlayer );
		if( entities.Size()>0 )
		{
		
			for( i = 0; i < entities.Size(); i += 1 )
			{
				victim = (CNewNPC)entities[i];
				if ( spells_checkAttitude( (CActor)victim ) )
				{
					damage = get_damage_value_for_projectile( (CActor)victim, get_spellpower_spells( true ) );
					
					dmg_action = new W3DamageAction in this;
					dmg_action.Initialize(thePlayer,victim,this,thePlayer.GetName()+"_sign",EHRT_None,CPS_Undefined,false,false,true,false);	
					dmg_action.SetProcessBuffsIfNoDamage(true);
					
					dmg_action.AddEffectInfo(EET_Knockdown, 2 );
					
					if ( spells_can_dismember( (CActor)victim ) )
					{
						dmg_action.SetForceExplosionDismemberment();
					}
					
					dmg_action.AddDamage( theGame.params.DAMAGE_NAME_ELEMENTAL, sp_elem_dmg_mod() * damage * 0.5 );
					dmg_action.AddDamage( theGame.params.DAMAGE_NAME_FIRE, 		sp_fire_dmg_mod() * damage * 0.5 );
					
					theGame.damageMgr.ProcessAction( dmg_action );
					delete dmg_action;
					
					effectent = SpellsCreateFXEntityAtPelvisTemp( getQSSpawner().AddCombat.addcombat_effects, true, victim );
					effectent.PlayEffect('flame');
					effectent.PlayEffect('burn_sound');
					effectent.StopAllEffectsAfter(1);
					effectent.DestroyAfter(5);
				}
			}
		}
	}
}

class SpellsSpearLine extends W3TraceGroundProjectile
{
	var action 				: W3DamageAction;
	var damage 				: float;
	var spellpower_final 	: float;

	event OnSpawned( spawnData : SEntitySpawnData )
	{	
	}
	
	event OnProjectileCollision( pos, normal : Vector, collidingComponent : CComponent, hitCollisionsGroups : array< name >, actorIndex : int, shapeIndex : int )
	{
		var attAction							: W3Action_Attack;
		var target								: CActor;
		var damage_value						: float;
	
		if ( !isActive || IsStopped() )
		{
			return true;
		}
		
		if(collidingComponent)
			victim = (CGameplayEntity)collidingComponent.GetEntity();
		else
			victim = NULL;
		
		super.OnProjectileCollision(pos, normal, collidingComponent, hitCollisionsGroups, actorIndex, shapeIndex);
		
		if ( victim && !collidedEntities.Contains(victim) && victim != thePlayer && spells_checkAttitude( (CActor)victim ) && victim.IsAlive())
		{
			target = (CActor)victim;
		
			damage_value = get_damage_value_for_cone_far( target, get_spellpower_spells( true ) );
			
			action =  new W3DamageAction in this;
			action.Initialize(thePlayer,target,this,thePlayer.GetName()+"_sign",EHRT_None,CPS_Undefined,false, false, true, false );
			action.SetProcessBuffsIfNoDamage(true);
			action.SetHitEffect('');
			action.SetHitEffect('', true );
			action.SetHitEffect('', false, true);
			action.SetHitEffect('', true, true);
			action.SetHitReactionType(EHRT_Heavy);
			action.SetHitAnimationPlayType(EAHA_Default);
			
			action.AddDamage( theGame.params.DAMAGE_NAME_ELEMENTAL, sp_elem_dmg_mod() * damage_value * 0.5 );
			action.AddDamage( theGame.params.DAMAGE_NAME_FIRE, 		sp_fire_dmg_mod() * damage_value * 0.5 );
			action.AddEffectInfo( EET_SpellsSlowDownCritical, MaxF( 3, MinF( 8, get_spellpower_spells( true ) *3 ) ) );
			
			if ( spells_can_dismember( target ) )
			{
				action.SetForceExplosionDismemberment();
			}
			
			theGame.damageMgr.ProcessAction( action );
			delete action;
		}
	}
}

class SpellsSpearLineSpears extends W3TraceGroundProjectile
{
	var action 				: W3DamageAction;
	var damage 				: float;
	var spellpower_final 	: float;

	event OnSpawned( spawnData : SEntitySpawnData )
	{	
	}
	
	event OnProjectileCollision( pos, normal : Vector, collidingComponent : CComponent, hitCollisionsGroups : array< name >, actorIndex : int, shapeIndex : int )
	{
		var attAction							: W3Action_Attack;
		var target								: CActor;
		var damage_value						: float;
	
		if ( !isActive || IsStopped() )
		{
			return true;
		}
		
		if(collidingComponent)
			victim = (CGameplayEntity)collidingComponent.GetEntity();
		else
			victim = NULL;
		
		super.OnProjectileCollision(pos, normal, collidingComponent, hitCollisionsGroups, actorIndex, shapeIndex);
		
		if ( victim && !collidedEntities.Contains(victim) && victim != thePlayer && spells_checkAttitude( (CActor)victim ) && victim.IsAlive())
		{
			target = (CActor)victim;
		
			((CActor)target).AddAbility( 'DisableFinishers', true );
		
			attAction = new W3Action_Attack in theGame.damageMgr;
			attAction.Init( (CGameplayEntity)thePlayer, target, thePlayer, thePlayer.GetInventory().GetItemFromSlot( 'r_weapon' ), 
			theGame.params.ATTACK_NAME_HEAVY, thePlayer.GetName(), EHRT_Heavy, false, false, theGame.params.ATTACK_NAME_HEAVY, AST_DiagonalUp, ASD_DownUp, true, false, false, false, , , , , );
			
			attAction.SetSoundAttackType( 'wpn_slice' );
			
			//attAction.SetCriticalHit();
			attAction.AddEffectInfo( EET_Knockdown, 1 );
			
			attAction.AddDamage(theGame.params.DAMAGE_NAME_DIRECT, attAction.GetDamageValueTotal() * 0.5 );
			
			theGame.damageMgr.ProcessAction( attAction );	
	
			
			if ( ( (CNewNPC)target).IsShielded( NULL ) )
			{
				( (CNewNPC)target).ProcessShieldDestruction();
			}
	
			delete attAction;
			
			((CActor)target).RemoveAbility( 'DisableFinishers' );
		}
	}
}


statemachine class W3SpellsSpearShortLightning extends CGameplayEntity 
{	
	var storm 					: CEntity;
	var envid 					: int; 
	var environment 			: CEnvironmentDefinition;
	var env_set					: bool;
	var initialDuration			: float;
	
	event OnSpawned( spawnData : SEntitySpawnData )
	{
		if ( !theSound.SoundIsBankLoaded("qu_nml_103.bnk") )
		{
			theSound.SoundLoadBank( "qu_nml_103.bnk", true );
		}
		
		initialDuration = 5;
		
		GotoState('SpearShortLightingProcess');
	}
}

state SpearShortLightingProcess in W3SpellsSpearShortLightning
{
	var lightning_strike_tmp			: CEntityTemplate;
	var ground_tmp						: CEntityTemplate;
	var lightning_strike, ground		: CEntity;
	var stormpos						: Vector;
	var randY, randX, rand				: float;
	var actors							: array<CActor>;
	var actEnts							: array< CGameplayEntity >;
	var timeDestroy						: float;
	var i 								: int;

	event OnEnterState( prevStateName : name )
	{
		//theGame.witcherLog.AddMessage("Old Gods Storm    "  );	
		lightning_strike_tmp = getQSSpawner().AddCombat.addcombat_spear_lightning_strike;
		ground_tmp = getQSSpawner().AddCombat.addcombat_spear_lightning_ground_fx;
		process_spear_lightning_init();
	}
	
	private entry function process_spear_lightning_init()
	{
		var actor : CActor;
	
		Sleep( 0.5 );
		
		actors = thePlayer.GetNPCsAndPlayersInRange( 20, 100, , FLAG_OnlyAliveActors );
		
		for( i=actors.Size()-1; i>=0; i-=1)
		//for( i=0; i<actors.Size(); i+=1 )
		{	
			if ( !spells_checkAttitude( actors[i] ) )
			{
				actors.EraseFast( i );
			}
		}
		
		timeDestroy = parent.initialDuration + actors.Size()*0.7;
		//theGame.witcherLog.AddMessage("<font size=\"40\">" + timeDestroy + "</font>"  );
		
		parent.DestroyAfter( timeDestroy );
	
		while( true )
		{
			if ( RandF() < 0.4 && actors.Size()>0 )
			{
				actors.Clear();
				actors = thePlayer.GetNPCsAndPlayersInRange( 20, 100, , FLAG_OnlyAliveActors );
				
				for( i=actors.Size()-1; i>=0; i-=1)
				//for( i=0; i<actors.Size(); i+=1 )
				{	
					if ( !spells_checkAttitude( actors[i] ) )
					{
						actors.EraseFast( i );
					}
				}
				
				actor = actors[ RandRange( actors.Size() ) ];
				stormpos = actor.GetWorldPosition();
				dealDamageLightningStrikeSpear( actor );
			}
			else
			{
				stormpos = thePlayer.GetWorldPosition();
				randY = RandRangeF( 12.0, 2.0 );
				randX = RandRangeF( 12.0, 2.0 );
				
				if( RandF() <0.5 )	{ stormpos.Y += randY; }	else{ stormpos.Y -= randY; }
				if( RandF() <0.5 ) 	{ stormpos.X += randX; }	else{ stormpos.X -= randX; } 
				
				actEnts.Clear();
				FindGameplayEntitiesInCylinder( actEnts, stormpos, 1.5, 3, 100, , FLAG_OnlyAliveActors+FLAG_ExcludePlayer );
				
				for( i = 0; i < actEnts.Size(); i += 1 )
				{
					actor = (CActor)actEnts[i];
					if ( actor && actor.IsAlive() && spells_checkAttitude( actor ) )
					{
						dealDamageLightningStrikeSpear( actor, true );
					}
				}
			}
			
			stormpos = find_position_spells( stormpos );
			
			ground = theGame.CreateEntity( ground_tmp, stormpos );
			ground.PlayEffect('burn_sound');
			ground.StopAllEffectsAfter(3);
			ground.DestroyAfter(10);
			
			lightning_strike = theGame.CreateEntity( lightning_strike_tmp, stormpos );
			lightning_strike.StopAllEffectsAfter(4);
			lightning_strike.DestroyAfter(10);
			lightning_strike.SoundEvent("qu_nml_103_lightning");
			
			Sleep(0.3);
		}
	}
	
	function dealDamageLightningStrikeSpear( actor : CActor, optional reduce : bool )
	{
		var strike 							: W3DamageAction;
		var strikedmg						: float;
	
		strike =  new W3DamageAction in theGame.damageMgr;
		strike.Initialize( thePlayer, actor, this, thePlayer.GetName()+"_sign", EHRT_None, CPS_Undefined, false, false, true, false);
		
		/*
		strikedmg = actor.GetMaxHealth()*0.2; 											
		strikedmg += strikedmg * ( get_spellpower_spells( true ) * get_spellpower_mult() );
		strikedmg *= RandRangeF( 1.3, 0.7 );
		strikedmg += strikedmg * get_storm_dmg_mod();
		strikedmg += strikedmg * get_overall_mult();
		*/
		
		strikedmg = get_damage_value_for_cone( actor, get_spellpower_spells( true ) );
		
		if ( reduce )
		{
			strikedmg *= 0.5;
		}
		
		strike.AddDamage( theGame.params.DAMAGE_NAME_SHOCK, sp_shock_dmg_mod() 	* strikedmg * 0.5 );
		strike.AddDamage( theGame.params.DAMAGE_NAME_FIRE, 	sp_fire_dmg_mod() 	* strikedmg * 0.5 );
		strike.SetHitAnimationPlayType(EAHA_ForceNo);
		strike.SetProcessBuffsIfNoDamage(true);
		
		if ( spells_can_dismember( actor ) )
		{
			strike.SetForceExplosionDismemberment();
		}
		
		if ( RandF() < 0.33 )
		{
			strike.AddEffectInfo( EET_Burning, 1);
		}
		else
		{
			strike.AddEffectInfo( EET_Stagger );
		}
		
		theGame.damageMgr.ProcessAction( strike );
		delete strike;
	}
}






