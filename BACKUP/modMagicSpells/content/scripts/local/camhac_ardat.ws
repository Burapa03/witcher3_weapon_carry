state camera_ardat_state in CR4Player extends ExtendedMovable 
{
	var was_in_combat			: bool;
	var fovOrig 				: float;
	var gameCamera 			: CCustomCamera;
	var is_aiming_enhance		: bool;
	var current_sign			: ESignType;
	var handBoneIdx			: int;
	var headBoneIdx			: int;
	
	event OnEnterState( prevStateName : name )
	{
		super.OnEnterState(prevStateName);
		
		theGame.GetGameCamera().ChangePivotRotationController( 'AimThrow' );
		theGame.GetGameCamera().ChangePivotDistanceController( 'SignChannel' );
		
		headBoneIdx = parent.GetHeadBoneIndex();
		handBoneIdx = parent.GetBoneIndex( 'torso3' );
		
		
		theInput.SetContext('Combat');
		
		gameCamera = (CCustomCamera)theCamera.GetTopmostCameraObject();
		fovOrig = gameCamera.fov;
	}
	
	
	event OnArdatShootStart()
	{
		ArdatShootStart();
	}
	event OnArdatShootStart2()
	{
		ArdatShootStart();
	}
	event OnArdatShootStart3()
	{
		ArdatShootStart();
	}
	event OnArdatShootStart4()
	{
		ArdatShootStart();
	}
	
	event OnArdatShootEnd()
	{
		ArdatShootEnd();
	}
	event OnArdatShootEnd2()
	{
		ArdatShootEnd();
	}
	event OnArdatShootEnd3()
	{
		ArdatShootEnd();
	}
	event OnArdatShootEnd4()
	{
		ArdatShootEnd();
	}
	
	
	event OnArdatShootEndStart()
	{
		ArdatShootEndStart();
	}
	event OnArdatShootEndStart2()
	{
		ArdatShootEndStart();
	}
	event OnArdatShootEndStart3()
	{
		ArdatShootEndStart();
	}
	event OnArdatShootEndStart4()
	{
		ArdatShootEndStart();
	}
	
	event OnArdatShootEndEnd()
	{
		ArdatShootEndEnd();
	}
	event OnArdatShootEndEnd2()
	{
		ArdatShootEndEnd();
	}
	event OnArdatShootEndEnd3()
	{
		ArdatShootEndEnd();
	}
	event OnArdatShootEndEnd4()
	{
		ArdatShootEndEnd();
	}
	
	
	function ArdatShootStart()
	{
		GetArdatBow().OnShootStart();
	}
	function ArdatShootEnd()
	{
		GetArdatBow().OnShootEnd();
	}
	
	function ArdatShootEndStart()
	{
		GetArdatBow().OnShootEndStart();
	}
	function ArdatShootEndEnd()
	{
		GetArdatBow().OnShootEndEnd();
	}
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	event OnArdatAttackStart()
	{
	}
	
	event OnArdatIdleStart()
	{
		GetArdatBow().OnIdleStart();
	}
	event OnArdatIdleEnd()
	{
	}
	
	event OnArdatWalkStart()
	{
		GetArdatBow().OnWalkStart();
	}
	event OnArdatWalkEnd()
	{
		GetArdatBow().OnWalkEnd();
	}
	
	event OnArdatAimLoopStart()
	{
		GetArdatBow().OnAimLoopStart();
	}
	event OnArdatAimLoopEnd()
	{
		GetArdatBow().OnAimLoopEnd();
	}
	
	
	event OnArdatAimStart()
	{
		GetArdatBow().OnAimStart();
	}
	event OnArdatAimEnd()
	{
		GetArdatBow().OnAimEnd();
	}
	
	event OnArdatReloadStart()
	{
		GetArdatBow().OnReloadStart();
	}
	event OnArdatReloadEnd()
	{
		GetArdatBow().OnReloadEnd();
	}
	
	/*
	event OnReactToBeingHit( damageAction : W3DamageAction )
	{
		GetArdatBow().OnDeinit_ardat_aiming( false );
		parent.OnReactToBeingHit( damageAction );
	}
	*/
	
	
	
	event OnStateCanGoToCombat()
	{
	}
	
	function processOrientation()
	{
		var entMat				: Matrix;
		var actor 				: CActor;
		var lookAtTarget		: Vector;
		var actorPos			: Vector;
		var boneIdx 			: int;
		var tempVec			: Vector;
		
		//parent.oTCameraPitchOffset = 0;
		//parent.oTCameraOffset = 30;
		
		//if ( parent.GetOrientationTarget() == OT_CustomHeading )
		//{
			if( !GetArdatBow().ardat_aiming )
			{
				actor = GetArdatBow().actor;
			
				if ( actor )
				{
					boneIdx = actor.GetTorsoBoneIndex();
				
					if ( !( actor.aimVector.X == 0 && actor.aimVector.Y == 0 && actor.aimVector.Z == 0 ) )
					{
						entMat = actor.GetLocalToWorld();
						lookAtTarget = VecTransform( entMat, actor.aimVector );
					}	
					else if ( boneIdx >= 0 )
					{
						lookAtTarget = MatrixGetTranslation( actor.GetBoneWorldMatrixByIndex( boneIdx ) );
					}	
					else
					{
						actorPos = actor.GetWorldPosition();
						lookAtTarget = actorPos;
						lookAtTarget.Z += ( ((CMovingPhysicalAgentComponent)actor.GetMovingAgentComponent()).GetCapsuleHeight() * 0.5 );
					}
					
					parent.SetBehaviorVariable( 'lookatOn', 1 );
					parent.SetBehaviorVectorVariable( 'lookAtTarget', lookAtTarget );
				}
				else
				{
					//lookAtTarget = theCamera.GetCameraPosition() + theCamera.GetCameraDirection()*5;
				}
			}
			else
			{
				lookAtTarget = thePlayer.playerAiming.GetThrowPosition();
				
				parent.SetBehaviorVariable( 'lookatOn', 1 );
				parent.SetBehaviorVectorVariable( 'lookAtTarget', lookAtTarget );
			}
			
		//}
	}
	public function UpdateLookAtVariablesCopy( lookAtTargetActive : float, lookAtTarget : Vector )
	{
		var sourceToTargetVector		: Vector;
		var pitch						: float;
		var sourcePos					: Vector;
		var angleDiff					: float;

		lookAtTarget.W = 0.0f;
		

	
		//angleDiff = AngleDistance( VecHeading( lookAtTarget - parent.GetWorldPosition() ), parent.GetHeading() ) / 180.f;
		parent.SetBehaviorVariable( 'lookatOn', lookAtTargetActive );
		parent.SetBehaviorVectorVariable( 'lookAtTarget', lookAtTarget );
		//parent.SetBehaviorVectorVariable( 'lookAtTarget2', lookAtTarget );
		//parent.SetBehaviorVariable( 'lookatToHeadingDiffYaw', angleDiff );
		//parent.SetBehaviorVariable( 'lookatToHeadingDiffYawForOverlay', angleDiff );
		
		/*
		if ( headBoneIdx >= 0 )
			sourcePos = MatrixGetTranslation( parent.GetBoneWorldMatrixByIndex( headBoneIdx ) );
		else
			sourcePos = parent.GetWorldPosition();
		*/
		/*
		sourcePos = MatrixGetTranslation( parent.GetBoneWorldMatrixByIndex( headBoneIdx ) );
		//sourcePos = MatrixGetTranslation( parent.GetBoneWorldMatrixByIndex( handBoneIdx ) );
		//sourcePos = GetArdatBow().GetWorldPosition();
		
		sourceToTargetVector = VecNormalize( lookAtTarget - sourcePos );
		pitch = Rad2Deg( AsinF( ClampF( sourceToTargetVector.Z, -1.0f, 1.0f ) ) );

		if ( lookAtTarget.X == sourcePos.X && lookAtTarget.Y == sourcePos.Y )
		{
			pitch = lookAtTarget.Z < sourcePos.Z? -90 : 90;
		}
		
		parent.SetBehaviorVariable( 'lookatToHeadingDiffPitch', pitch/90 );
		*/
	}
	
	event OnGameCameraTick( out moveData : SCameraMovementData, dt : float )
	{	
		processOrientation();
	
		ardatFocus( dt );
		
		if ( combat_camera_for_spells( moveData, dt, 0 ) ) 
		{ 
			return true; 
		}
		else
		{
			
			super.OnGameCameraTick( moveData, dt );
		}
		
	}
	
	event OnGameCameraPostTick( out moveData : SCameraMovementData, dt : float )
	{
		if ( ( parent.IsCameraLockedToTarget() ) )
		{
			UpdateCameraInterior( moveData, dt );
			return true;
		}
		
		
		return true;
		//if ( combat_camera_for_spells( moveData, dt, 1 ) ) { return true; } // magic_spells_revamped
	}
	
	event OnStateCanUpdateExplorationSubstates()
	{
		//theGame.witcherLog.AddMessage( "OnStateCanUpdateExplorationSubstates" );
		return true;
	}
	
	event OnLeaveState( nextStateName : name )
	{
		parent.RemoveCustomOrientationTarget( 'MagicSpellsArdat' );
	
		if ( is_aiming_enhance )
		{
			is_aiming_enhance = false;
			GetArdatBow().set_is_aiming_enhance( false );
			GetArdatBow().slow_mo_aim( false );
		}
	
		if ( fovOrig != gameCamera.fov )
		{
			gameCamera.fov = fovOrig;
			//theGame.witcherLog.AddMessage( "fov fix" );
		}
	
		super.OnLeaveState(nextStateName);
	}
	
	
	function ardatFocus( timeDelta : float )
	{
		var gameCamera 					: CCustomCamera;
		var fov_val						: float;
		var _tempVelocity 				: float;
	
		//parent.oTCameraPitchOffset = 0;
		//parent.oTCameraOffset = 30;
	
		gameCamera = (CCustomCamera)theCamera.GetTopmostCameraObject();
		
		if ( GetArdatBow().ardat_aiming && theInput.IsActionPressed( GetArdatBow().focus_action_key ) && GetArdatBow().canApplySlowmo )
		{
			DampFloatSpring( gameCamera.fov, _tempVelocity, 35.0, 0.08, timeDelta );
			if ( !is_aiming_enhance && theGame.GetTimeScale() == 1 )
			{
				if ( !thePlayer.HasBuff( EET_Blizzard ) && !thePlayer.HasBuff( EET_EyeOfTheStorm ) )
				{
					is_aiming_enhance = true;
					GetArdatBow().set_is_aiming_enhance( true );
					GetArdatBow().slow_mo_aim( true );
				}
			}
		}
		else
		{
			DampFloatSpring( gameCamera.fov, _tempVelocity, fovOrig, 0.08, timeDelta );
			if ( is_aiming_enhance && !GetArdatBow().shoot_reload )
			{
				is_aiming_enhance = false;
				
				GetArdatBow().set_is_aiming_enhance( false );
				GetArdatBow().slow_mo_aim( false );
			}
		}
	}
	
	
	function combat_camera_for_spells( out moveData : SCameraMovementData, timeDelta : float, num : int ) : bool
	{	
		var screenSpaceOffset				: float;
		var screenSpaceOffsetFwd 		: float;
		var screenSpaceOffsetUp			: float;
		var heading						: float;
		var pitch							: float;
		var playerToTargetRot 			: EulerAngles;
		var rightOffset					: float = -20.f;
		var leftOffset						: float = 15.f;
		var angles							: EulerAngles;
		var oTCameraOffset1 				: float;
		var X, Y, Z						: float;
		var vec							: Vector;
		var target 						: CActor;
		
		
		if( GetArdatBow().ardat_aiming )
		{
			if ( num == 1 ) { return true; }
		
			
			
			X = StringToFloat( theGame.GetInGameConfigWrapper().GetVarValue( 'magic_spells_ardat', 'camera_ardatbow_x' ) );
			Y = StringToFloat( theGame.GetInGameConfigWrapper().GetVarValue( 'magic_spells_ardat', 'camera_ardatbow_y' ) );
			Z = StringToFloat( theGame.GetInGameConfigWrapper().GetVarValue( 'magic_spells_ardat', 'camera_ardatbow_z' ) );
		
			target = thePlayer.GetTarget();
		
			if( target )
			{
				if( ((CNewNPC)( target )).IsShielded( thePlayer ) )
					((CNewNPC)( target )).OnIncomingProjectile( true );
			}
		
			if ( GetArdatBow().input_pressed )
			{
				Y -= 1;
			}
			
			moveData.pivotRotationController = theGame.GetGameCamera().GetActivePivotRotationController();
			moveData.pivotDistanceController = theGame.GetGameCamera().GetActivePivotDistanceController();
			
			/*
			if ( thePlayer.oTCameraOffset != leftOffset && thePlayer.oTCameraOffset != rightOffset  )
			{
				if( ( thePlayer.interiorCamera && !thePlayer.moveTarget )
					|| ( AngleDistance( thePlayer.GetHeading(), moveData.pivotRotationValue.Yaw ) < 0 ) )
					oTCameraOffset1 = leftOffset;				
				else
					oTCameraOffset1 = rightOffset;
			}
			
			if ( oTCameraOffset1 == leftOffset )
			{
				screenSpaceOffset = 0.65f ;
				//thePlayer.oTCameraPitchOffset = 13.f; 
				
			}
			else if ( oTCameraOffset1 == rightOffset )
			{
				screenSpaceOffset = -0.65f ;
				//thePlayer.oTCameraPitchOffset = 13.f; 
				
			}
			
			
			x = StringToFloat( theGame.GetInGameConfigWrapper().GetVarValue( 'magic_spells_camera', 'camera_aiming_pos_x' ) );
			y = StringToFloat( theGame.GetInGameConfigWrapper().GetVarValue( 'magic_spells_camera', 'camera_aiming_pos_y' ) );
			z = StringToFloat( theGame.GetInGameConfigWrapper().GetVarValue( 'magic_spells_camera', 'camera_aiming_pos_z' ) );
			
			return GetMagicVigil().is_in_manual_aiming;
			
			
			*/
			
			
			screenSpaceOffset = 0.65f + X;
		
		
			moveData.pivotPositionController.offsetZ = 1.3f;
			/*
			if ( !thePlayer.delayCameraOrientationChange )
			{
				if ( thePlayer.GetOrientationTarget() == OT_Camera || thePlayer.GetOrientationTarget() == OT_CameraOffset )
				{
					if ( thePlayer.bRAxisReleased )
					{
						heading = moveData.pivotRotationValue.Yaw;
						pitch = moveData.pivotRotationValue.Pitch;
					}
					else
					{
						heading = moveData.pivotRotationValue.Yaw + thePlayer.oTCameraOffset;
						pitch = moveData.pivotRotationValue.Pitch; 
					}
				}
				else if ( thePlayer.GetOrientationTarget() == OT_Actor )
				{
					if ( thePlayer.GetDisplayTarget() )
						vec = thePlayer.GetDisplayTarget().GetWorldPosition() - thePlayer.GetWorldPosition();
					else if ( thePlayer.slideTarget )	
						vec = thePlayer.slideTarget.GetWorldPosition() - thePlayer.GetWorldPosition();
					else if ( thePlayer.GetTarget() )
						vec = thePlayer.GetTarget().GetWorldPosition() - thePlayer.GetWorldPosition();
					else
						vec = thePlayer.GetHeadingVector();
						
					angles = VecToRotation( vec );
					heading = angles.Yaw + thePlayer.oTCameraOffset;
					pitch = -angles.Pitch - thePlayer.oTCameraPitchOffset;
				}
				else
				{
					angles = VecToRotation( thePlayer.GetHeadingVector() );
					heading = angles.Yaw + thePlayer.oTCameraOffset;
					pitch = -angles.Pitch - thePlayer.oTCameraPitchOffset;
				}
			
				if ( !thePlayer.wasBRAxisPushed && ( !thePlayer.bRAxisReleased ) )
					thePlayer.wasBRAxisPushed = true;

				moveData.pivotRotationController.SetDesiredHeading( heading , 2.f );
				moveData.pivotRotationController.SetDesiredPitch( pitch );
			}
			else
			{*/
				moveData.pivotRotationController.SetDesiredHeading( moveData.pivotRotationValue.Yaw, 1.f );
				moveData.pivotRotationController.SetDesiredPitch( -thePlayer.oTCameraPitchOffset );
			//}
																	/*						// camera question
			if ( GetArdatBow() )
			{
				screenSpaceOffsetFwd = 1.8 ;
				screenSpaceOffsetUp = 0.4;
			} else 													*/
			if ( moveData.pivotRotationValue.Pitch <= 5.f && moveData.pivotRotationValue.Pitch >= -15.f )
			{
				screenSpaceOffsetFwd = 1.8;
				screenSpaceOffsetUp = 0.4 ;
			}
			else if ( moveData.pivotRotationValue.Pitch > 0 )
			{
				screenSpaceOffsetFwd = moveData.pivotRotationValue.Pitch*0.00727 + 1.275f;
				screenSpaceOffsetFwd = ClampF( screenSpaceOffsetFwd, screenSpaceOffsetFwd - 0.3, screenSpaceOffsetFwd + 0.4 );
				
				screenSpaceOffsetUp = -moveData.pivotRotationValue.Pitch*0.00727 + 0.4363f;
				screenSpaceOffsetUp = ClampF( screenSpaceOffsetUp, screenSpaceOffsetUp - 0.4, screenSpaceOffsetUp - 0.1 );		
			}
			else	
			{
				if ( thePlayer.GetCurrentlyCastSign() == ST_Axii )
				{
					screenSpaceOffsetFwd = -moveData.pivotRotationValue.Pitch*0.0425 + 0.8625f;		
					screenSpaceOffsetFwd = ClampF( screenSpaceOffsetFwd, screenSpaceOffsetFwd - 0.3, screenSpaceOffsetFwd + 0.5 );
				}
				else
				{
					screenSpaceOffsetFwd = -moveData.pivotRotationValue.Pitch*0.035 + 0.75f;
					screenSpaceOffsetFwd = ClampF( screenSpaceOffsetFwd, screenSpaceOffsetFwd - 0.3, screenSpaceOffsetFwd + 0.8 );
				}
				screenSpaceOffsetUp = -moveData.pivotRotationValue.Pitch*0.005 + 0.325f;
				screenSpaceOffsetUp = ClampF( screenSpaceOffsetUp, screenSpaceOffsetUp, screenSpaceOffsetUp + 0.1 );				
			}
				
			screenSpaceOffsetFwd += Y;	
			screenSpaceOffsetUp += Z;
				
			DampVectorSpring( moveData.cameraLocalSpaceOffset, moveData.cameraLocalSpaceOffsetVel, Vector( screenSpaceOffset, screenSpaceOffsetFwd, screenSpaceOffsetUp ), 0.25f, timeDelta );
			moveData.pivotDistanceController.SetDesiredDistance( 2.8f, 5.f );	
			moveData.pivotPositionController.SetDesiredPosition( thePlayer.GetWorldPosition() );		
		
		
			return true;
		}
		else
		{
			return false;
		}
	}	
}

function ShowCrosshairArdat( value : bool, optional add_stuff : bool )
{
	var hud : CR4ScriptedHud;
	var module : CR4HudModuleCrosshair;
	var moduleItemInfo : CR4HudModuleItemInfo;
	var CustomEffect									: SCustomEffectParams;
	
	if ( value )
	{
		thePlayer.playerAiming.StartAiming( spells_em_bolt() );
		GetArdatBow().AddTimer('remove_aim_slowmo', 0.55 );
		thePlayer.PushState('camera_ardat_state');
	}
	else
	{
		thePlayer.playerAiming.StopAiming();
		if ( !theGame.IsDialogOrCutscenePlaying() )
		{
			thePlayer.GotoState('Combat');
			thePlayer.SetPlayerCombatStance( PCS_AlertNear, true );
		}
	}
	
	
	/*
	hud = (CR4ScriptedHud)theGame.GetHud();
	module = (CR4HudModuleCrosshair)hud.GetHudModule("CrosshairModule");
	moduleItemInfo = (CR4HudModuleItemInfo)hud.GetHudModule("ItemInfoModule");
	module.ShowElement( value, false );
	moduleItemInfo.ShowElementIgnoreState(value,false);
	*/
	
	if ( !value )
	{
		thePlayer.RemoveCustomOrientationTarget( 'MagicSpellsArdat' );
	}
}	


