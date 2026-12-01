import {installRoyalBankAndMint} from './city-royal-bank.mjs?v=memo-1';
import {installPostOffice} from './city-post-office.mjs?v=memo-1';
import {stageTreacleFrontage,revealTreacleFootway,drawTreacleApproachLabels} from './city-treacle-frontage.mjs?v=memo-1';
import {createE025Receiver,recoverE025Patrol} from './city-section-e025-receiver.mjs';
import {createSmallGodsFrontage,recoverSmallGodsPatrol} from './city-section-small-gods.mjs';
import {createSectionS041Reuse} from './city-section-s041-reuse.mjs?v=p21-b450-s041';
import {createSectionS036Reuse} from './city-section-s036-reuse.mjs?v=p21-b449-s036';
import {createSectionS052Reuse} from './city-section-s052-reuse.mjs?v=p21-b410-merge';
import {createSectionS048Reuse} from './city-section-s048-reuse.mjs?v=p21-b410-merge';
import {createSectionS039Reuse} from './city-section-s039-reuse.mjs?v=p21-b407-s039-reuse';
import {createSectionS042Reuse} from './city-section-s042-reuse.mjs?v=p21-b407-s039-reuse';
import {createSectionS054Reuse} from './city-section-s054-reuse.mjs?v=p21-b407-s039-reuse';
import {createSectionS030S031Reuse} from './city-section-s030-s031-reuse.mjs?v=p21-b407-s039-reuse';
import {createSectionS035Reuse} from './city-section-s035-reuse.mjs?v=p21-b407-s039-reuse';
import {createSectionS037Reuse} from './city-section-s037-reuse.mjs?v=p21-b407-s039-reuse';
import {createSectionS043Reuse} from './city-section-s043-reuse.mjs?v=p21-b407-s039-reuse';
import {createSectionS040Reuse} from './city-section-s040-reuse.mjs?v=p21-b407-s039-reuse';
import {createSectionS059Reuse} from './city-section-s059-reuse.mjs?v=p21-b407-s039-reuse';
import {createSectionS061Reuse} from './city-section-s061-reuse.mjs?v=p21-b407-s039-reuse';
import {createSectionS057Reuse} from './city-section-s057-reuse.mjs?v=p21-b407-s039-reuse';
import {createSectionS055Reuse} from './city-section-s055-reuse.mjs?v=p21-b407-s039-reuse';
import {createSectionCunning} from './city-section-cunning.mjs?v=p21-b407-s039-reuse';
import {createSectionParkLane} from './city-section-parklane.mjs?v=p21-b407-s039-reuse';
import {createDoorGroundReveal} from './city-door-ground-reveal.mjs?v=p21-b407-s039-reuse';
import {createMate481S007,applyS007GroundReveal} from './city-mate-481-s007.mjs?v=p21-b519-street-streaming';
import {createMate481S008,applyS008GroundReveal} from './city-mate-481-s008.mjs?v=p21-b519-street-streaming';
import {createMate481S009,applyS009GroundReveal} from './city-mate-481-s009.mjs?v=p21-b519-street-streaming';
import {createMate481S015,applyS015GroundReveal} from './city-mate-481-s015.mjs?v=p21-b519-street-streaming';
import {createMate481S016,applyS016GroundReveal} from './city-mate-481-s016.mjs?v=p21-b519-street-streaming';
import {createMate481S017,applyS017GroundReveal} from './city-mate-481-s017.mjs?v=p21-b519-street-streaming';
import {createMate481S020,applyS020GroundReveal} from './city-mate-481-s020.mjs?v=p21-b519-street-streaming';
import {createMate481S021} from './city-mate-481-s021.mjs?v=p21-b519-street-streaming';
import {createMate481S022} from './city-mate-481-s022.mjs?v=p21-b519-street-streaming';
import {createSectionS013} from './city-section-s013.mjs?v=p21-b407-s039-reuse';
import {createSectionS014} from './city-section-s014.mjs?v=p21-b407-s039-reuse';
import {createSectionS025} from './city-section-s025.mjs?v=p21-b407-s039-reuse';
import {createSectionS044} from './city-section-s044.mjs?v=p21-b407-s039-reuse';
import {createSectionS028} from './city-section-s028.mjs?v=p21-b407-s039-reuse';
import {createSectionS032} from './city-section-s032.mjs?v=p21-b407-s039-reuse';
import {createSectionS038} from './city-section-s038.mjs?v=p21-b407-s039-reuse';
import {createSectionS045} from './city-section-s045.mjs?v=p21-b407-s039-reuse';
import {registerDocksideWindowPasses} from './city-dockside-window-passes.mjs?v=p21-b407-s039-reuse';
import {createMate481S006,applyS006GroundReveal} from './city-mate-481-s006.mjs?v=p21-b519-street-streaming';
import {createMate481S005,applyS005GroundReveal} from './city-mate-481-s005.mjs?v=p21-b519-street-streaming';
import {createMate481S004,applyS004GroundReveal} from './city-mate-481-s004.mjs?v=p21-b519-street-streaming';
import {createMate481S002,applyS002GroundReveal} from './city-mate-481-s002.mjs?v=p21-b519-street-streaming';
import {createMate481S003,applyS003GroundReveal} from './city-mate-481-s003.mjs?v=p21-b519-street-streaming';
import {createAnkhNorthHouses} from './city-ankh-north-houses.mjs?v=p21-b407-s039-reuse';
import {createDocksideHouses} from './city-dockside-houses.mjs?v=p21-b407-s039-reuse';
import {createE045WestReceiver,activateE045West,revealE045WestDoor} from './city-e045-west-infill.mjs?v=memo-1';
import {BLOCK as pavingBlock,createBlockCorrection} from './city-infill-ground301.mjs?v=p21-b407-s039-reuse-defer1';
import {createCityFortifications} from './city-fortifications.mjs?v=wallkit-5';
import {placeActionPrompt} from './city-action-prompt.mjs?v=p21-b407-s039-reuse';
import {updateImpClock} from './city-imp-clock.mjs?v=purse-street-leads';
import {applyPalaceApproachGround} from './city-palace-approach-ground.mjs?v=p21-b407-s039-reuse';
import {createN568Layered,applyN568DoorReveal,applyE045GroundReveal} from './city-e045-n568.mjs?v=p21-b478-e045-court-turn';
import {createS569Layered} from './city-e045-s569.mjs?v=p21-b474-e045-timber-light';
import {e045ContactAnchorRequests,e045WorkroomAnchorRequests} from './city-e045-contact-anchors.mjs?v=p21-b407-s039-reuse';
import {createHidePark,activateParkProps,recoverHidePark} from './city-hide-park.mjs?v=memo-1';
import {compileAtlasStreetsForStartup,createAtlasStreetSurface} from './city-atlas-streets.mjs?v=p21-b525-neighbourhood';
import {createE045PairReceiver,activateE045Pair,applyE045PairGroundReveal} from './city-e045-pair.mjs?v=memo-1';
import {createE046P03Receiver,activateE046P03} from './city-e046-p03.mjs?v=memo-1';
import {createE046P04P05Receiver,activateE046P04P05} from './city-e046-p04-p05.mjs?v=memo-1';
import {actorDepthRelation,constrainE045PairOrder} from './city-e045-pair-depth.mjs?v=p21-b407-s039-reuse';
import {createE045PairGround} from './city-e045-pair-ground.mjs?v=p21-b407-s039-reuse';
import {createE045WorkshopReceiver,activateE045Workshop} from './city-e045-workshop.mjs?v=memo-1';
import {createE046P06,activateE046P06,preserveE046P06Foreground,e046P06ForegroundOccludesMarker} from './city-e046-p06.mjs?v=memo-1';
import {createHideParkPremises,activateHideParkPremises,createHideParkApron} from './city-hide-park-premises.mjs?v=memo-1';
import {activateDrumPlot} from './city-drum-plot.mjs?v=2';
import {createCityGuide} from './city-guide.mjs?v=12';
import {createSquareMarket,activateSquareMarket} from './city-square-market.mjs?v=2';
import {createCountryside} from './city-countryside.mjs?v=4';
import {createHideParkNorth,activateHideParkNorth} from './city-hide-park-north.mjs?v=placed-1';
import {loadPalaceBReceiver} from './city-palace-b-receiver.mjs?v=p21-b516-palace-grid-refit';
import {recoverPalaceBSave} from './city-palace-b-save.mjs?v=p21-b407-s039-reuse';
import {approachRoofCutawayMask,walkingCutawayMask,walkingGroundSamples,e045PavingSweep} from './city-cutaway.mjs?v=p21-e045-paving-sweep-candidate';
import {bridgeFallbackCell,nearBridgeLanding} from './city-bridge-contact.mjs?v=p21-b407-s039-reuse';
import {createStartupImageBatch,PARCEL_STARTUP_PATHS} from './city-startup-images.mjs?v=p21-b407-s039-reuse';
import {queueImageWithRetry} from './city-image-retry.mjs?v=startup-recovery-v2';
import {createCityCarts} from './city-cart-runtime.mjs?v=p21-b521-street-budget';
import {createStreetLife,createStreetLifeWarmup} from './city-street-life.mjs?v=busier-1-style1';
import {constrainGuildActorOrder} from './city-guild-actor-depth.mjs?v=p21-b407-s039-reuse';
import {constrainResidentDepth} from './city-resident-depth.mjs?v=p21-b410-mobile-crowd';
import {buildWorldServices} from './city-services/shop-world-bindings.mjs?v=p21-b407-s039-reuse';
import {entranceLabel,drawEntranceSign,entranceHit,createDoorMarkerIndex,visibleEntranceMarkers} from './city-entrance-markers.mjs?v=hud-clear-1';
import {createParcel570Premise} from './parcel570-premise.mjs?v=p21-b407-s039-reuse';
import {createParcel569Premise} from './parcel569-premise.mjs?v=p21-b407-s039-reuse';
import {createParcel568Premise} from './parcel568-premise.mjs?v=p21-b407-s039-reuse';
import {createParcel613Premise} from './parcel613-premise.mjs?v=p21-b407-s039-reuse';
import {createParcel591Premise} from './parcel591-premise.mjs?v=p21-b407-s039-reuse';
import {createParcel583Premise} from './parcel583-premise.mjs?v=p21-b407-s039-reuse';
import {createParcel582Premise} from './parcel582-premise.mjs?v=p21-b407-s039-reuse';
import {createParcel562Premise} from './parcel562-premise.mjs?v=p21-b407-s039-reuse';
import {createParcel590Premise} from './parcel590-premise.mjs?v=p21-b407-s039-reuse';
import {installCityImageDiagnostics} from './city-image-diagnostics.mjs?v=p21-b407-s039-reuse';
import {createCityJSONLoader} from './city-json-loader.mjs?v=p21-b407-s039-reuse';
import {createE045Premise002} from './e045-premise-002.mjs?v=p21-b407-s039-reuse';
import {createE045Premise} from './e045-premise.mjs?v=p21-b407-s039-reuse';
import {bindCityAtlas} from './city-atlas-lifecycle.mjs?districts=2&v=map-guide-2';
import {fitWatchSquare} from './city-square-camera.mjs?v=p21-b407-s039-reuse';
import {createOperaTexture,createWornTile,sourceImageResidency} from './city-source-surfaces.mjs?v=p21-b407-s039-reuse';
import {bridgeDeckContains} from './city-bridge-contact.mjs?v=p21-b407-s039-reuse';
import {orderBridgeActors} from "./city-bridge-order.mjs?v=p21-b407-s039-reuse";
import {createCityFrameLoop} from './city-frame-loop.mjs?v=p21-b408-walking-frame-pacing';
import {drawLocalCutaway,localCutawayContains} from './city-local-cutaway.mjs?v=p21-b522-reveal-raster';
import {joinUniversityPublicFootways} from './city-university-walk-joins.mjs?v=p21-b532-university-links';
import {openPublicGround} from './city-open-ground.mjs?v=p21-b470-public-paving';
import {createBeats} from './cw-beats.mjs?v=1';
import {createFreeWalk,footProbeOffsets,palacePassageDrag} from './city-free-walk.mjs?v=junction-continuity-v3';
import {createSceneTiles} from './city-scene-tiles.mjs?v=3';
import {createAlphaCache} from './city-alpha-cache.mjs?v=p21-b410-mobile-crowd-worker3';
import {bindMapPointer} from './city-pointer.mjs?v=p21-pointer-release-guard';
import {createStreetStepper,walkDuration,streetPath,acceptStreetStep,streetTapPath,streetTapCellConnected,nextWalkTick} from './city-movement.mjs?v=junction-continuity-v3';
import {createTapRoutePlanner} from './city-tap-search.mjs?v=budget-1';
import {createPalacePrecinct} from './palace-precinct.mjs?v=p21-b407-s039-reuse';
import {createPalaceApproach} from './city-palace-approach.mjs?v=1';
import {mountDwarfMapCulture} from './dwarf-map-culture.mjs?v=p21-b407-s039-reuse';
import {createStreetLampNetwork} from './city-street-lamps.mjs?v=drum-large';
import {applyCityCutaways,cityCutawayEligible} from './city-cutaway.mjs?v=p21-e045-paving-sweep-candidate';
import {fitLegacyBuilding} from './city-legacy-fit.mjs?v=p21-b407-s039-reuse';
import {createWatchNeighbourhood} from './watch-neighbourhood.mjs?v=p21-b407-s039-reuse';
import {createShoplaneGround} from './shoplane-ground-v3.mjs?v=p21-shoplane-west-blend';
import {shadeNight,campaignClock,initializeCityClock} from './city-clock.mjs?v=game-time';
import {createBakedLighting} from './city-baked-lighting.mjs?v=p21-b520-night-pan-gpu1-tileclip1';
import {createCourtSurface} from './e045-court-surface.mjs?v=p21-b478-e045-court-turn';
import {createNeighbourhoodStreets} from './city-neighbourhood-streets.mjs?v=p21-b534-shades-footway';
import {createE045Riverfront} from './city-e045-riverfront.mjs?v=p21-b407-s039-reuse';
import {createOperaPublicSteps,fullBodyPublicApproach} from './city-public-approaches.mjs?v=p21-b407-s039-reuse';
import {createCityFootways} from './city-footways.mjs?v=strip-5';
import {createSectionS011} from './city-section-s011.mjs?v=p21-b407-s039-reuse';
import {createSectionS010} from './city-section-s010.mjs?v=p21-b407-s039-reuse';
import {createSectionS012} from './city-section-s012.mjs?v=p21-b407-s039-reuse';
import {createDocksideBuildings} from './city-dockside-buildings.mjs?v=p21-b407-s039-reuse';
import {createEdgeFill} from './city-edge-fill.mjs?v=3';
import {createNewBuildings,loadPalaceMainBlock,addStreetDoors} from './city-new-buildings.mjs?v=7';
import {createLandmarkExteriors} from './city-landmark-exteriors.mjs?v=drum-large';
import {createWharfingerStreets} from './wharfinger-streets.mjs?v=p21-b407-s039-reuse';
import {createDimwellWorkshop} from './dimwell-workshop.mjs?v=p21-b407-s039-reuse';
import {createE043Premise} from './e043-premise.mjs?v=p21-b407-s039-reuse';
import {createE043Premise002} from './e043-premise-002.mjs?v=p21-b407-s039-reuse';
import {createE043Premise003} from './e043-premise-003.mjs?v=p21-b407-s039-reuse';
import {createE043Premise004} from './e043-premise-004.mjs?v=p21-b407-s039-reuse';
import {GroundFrameCache} from './city-ground-cache.mjs?v=scroll-2';
import {GroundTiles} from './city-ground-tiles.mjs?v=2';
import {createSceneryIndex} from './city-scenery-index.mjs?v=p21-b407-s039-reuse';
import {createQuayWallPainter} from './river-quay-walls.mjs?v=p21-b407-s039-reuse';
import {createPavingUnderlay,CITY_LAND_FINISH} from './city-paving.mjs?v=strip-1';
import {createUniversityCampus} from './university-campus.mjs?v=p21-b407-s039-reuse';
import './cw-joystick.js?v=p21-b407-s039-reuse';
import './cw-locomotion.js?v=p21-b407-s039-reuse';
import {installWaterCollision} from './city-water-collision.mjs?v=p21-b407-s039-reuse';
import {compileCity,pathBetween,project,unproject,key,stateKey,engine,rectCells,pointIn,distance,validSave,manualNeighbour,manualDirectionalNeighbour} from './city-core.mjs?v=junction-continuity-v3';
import {registerHouse} from './city-quarter.mjs?v=p21-b407-s039-reuse';
import {bridgeInFront,bridgePlacement,bridgeGroundReceiver,bridgeWaterSpan,PONS} from './city-art.mjs?v=p21-b407-s039-reuse';
import {createUniversityView} from './university-view.mjs?v=p21-b407-s039-reuse';
import {GroundPainter,groundView,intersects} from './city-ground.mjs?v=p21-b407-s039-reuse';
import {createCityImageDensity} from './city-image-density.mjs?v=half-art-1-shrink1';
import {createPhoneBudget} from './city-phone-budget.mjs?v=p21-b407-s039-reuse';
import {BRIDGE_LOCAL_CUTAWAY_TRANSMISSION,BridgePainter,bridgeHouseCutawayEligible,bridgeActorInFront,bridgeLocalCutawayContains,bridgeLocalCutawayEligible,bridgeLocalCutawayMask} from './city-bridges.mjs?v=p21-bridge-layer-cache';
import {createActorPainter} from './character-actors.mjs?v=rooms-complete-1-sheet12-d28-nc1-bmp2-paint1-style2-lite1';
import {createUniversityStreets} from './university-streets.mjs?v=phone-deferred-v2';
import {createShadesStreets} from './shades-streets.mjs?v=p21-b407-s039-reuse';
import {createRiverPainter} from './city-river.mjs?v=river-sliced-1';
import {createRiverDetailPlanSliced,createRiverOutlinePlan} from './river-character.mjs?v=river-sliced-1';
import {cityLocationLabel} from './city-location-labels.mjs?v=p21-b407-s039-reuse';
import {loadStartupCache,startupCheck,worldFingerprint} from './city-startup-cache.mjs?v=cw2';
installCityImageDiagnostics({onFailure:details=>{window.CWCityImageFailure=details;}});
const $=id=>document.getElementById(id),KEY='city_watch_lab01_v07_city';
const startupBegan=performance.now(),startupTiming=window.CWStartupTiming=[];function startupMark(id){const ms=Math.round(performance.now()-startupBegan);startupTiming.push({id,ms});console.info('CW-STARTUP',id,ms);}
const startupCachePromise=loadStartupCache();
window.CWPhoneBoot?.stage('Checking your patrol');
await window.CW_LAB.prepare();
window.CWPhoneBoot?.stage('Loading officers');
const WALK_STEP_MS=globalThis.CWLocomotion.profile.cityStepMS;
const characterPainter=await createActorPainter({stepMS:WALK_STEP_MS,durationForStep:(from,to)=>walkDuration(from,to,WALK_STEP_MS,{screenSpeed:true}),canInterpolateDiagonal:(from,to)=>{
 const accepted=manualDirectionalNeighbour(world,from,to[0]-from[0],to[1]-from[1]);
 return !!accepted&&stateKey(accepted)===stateKey(to);
}});
window.CWPhoneBoot?.stage('Preparing city streets');
const campaign=window.CWP21State.create(localStorage);
campaign.campaign(initializeCityClock(campaign.read().state));
campaign.project();
window.CWRecruitmentPending=!(campaign.read().state.flags.watchOathVersion&&campaign.read().state.flags.recruitName);
import {createGapFrontages} from './city-mate-street304.mjs?v=p21-b407-s039-reuse';
const read=createCityJSONLoader();
window.CWPhoneBoot?.stage('Reading city layout');
const [data,precinct,roofs,recruit,colon,ds,quarter,infill,pons,cobbles,allBridges,bankContacts,riverContract]=await Promise.all(['assets/city-v07/city-design.json?v=guild-trim-1','assets/team-v05/precinct-rc1.json','assets/city-v07/roof-parcels.json','assets/team-v05/watch-recruit.json','assets/team-v05/colon.json','assets/graphics-p17/dolly_sisters/metadata/sprites.json','assets/city-v09/watch-quarter.json','assets/city-v010/adjoining-block.json','assets/city-v010/pons/manifest.json','assets/city-v011/cobbles/manifest.json','assets/river-bridges-v1/bridges.json?v=waterline-1','assets/river-bridges-v1/bank-contacts.json','assets/river-bridges-v1/river.json'].map(read)).catch(e=>{$('city-message').textContent=e.message;throw e;});
const world=compileCity(data,precinct),riverPainter=createRiverPainter(riverContract),canvas=$('city-scene'),ctx=canvas.getContext('2d',{alpha:false}),canvasCtx=ctx,base=[126,132],origin=project(base),local=p=>[p[0]+126,p[1]+132];
let riverAppearance=null,riverDetailJob=null;
const parkRegistration=await read('assets/hide-park260/registration.json');
world.water.push(parkRegistration.pondPolygon);
const waterCollision=installWaterCollision(world,riverContract,allBridges);
const LITE=/[?&]lite=1(&|$)/.test(location.search);
// Mark 29 Nov 2026 chose "mostly lite" for phones: 3 walking townspeople, no carts, 0.75x drawing,
// night kept. ?crowd=1 brings the full street back.
const FULL_CROWD=/[?&]crowd=1(&|$)/.test(location.search);
let clockSlot=-1,cityClock=campaignClock(LITE?'?lighting-preview=day':location.search,window.CWP21State?.create(localStorage).read().state);
let visibleEntranceDoors=[];
let tapPlanner=null,tapRouteGoal=null,tapRouteMeta=null;
// Phones get a closer street-level view (22 Nov 2026); larger screens keep 1.
const DEFAULT_CITY_ZOOM=(typeof matchMedia==='function'&&matchMedia('(max-width: 600px)').matches)?1.25:1;
let player=[126,132,'RC1'],npc=[121,135,'RC1'],route=[],routeNotice=false,arrival=null,npcRoute=[],steps=0,blocked=0,visits=new Set(),zoom=DEFAULT_CITY_ZOOM,cam={x:origin.x+75,y:origin.y-180},follow=false,cameraMode='front',inspectedBridge=null,fade=true,sound=false,lastMove=0,routeStepMS=WALK_STEP_MS,lastNPC=0,npcStop=0,frameCost=0,ready=false,saveError='',faded=[],minimumTransmission=1,roomPending=false;
let savedNavigation=null;
try{const u=campaign.read();savedNavigation=u;const v={version:7,position:u.position,steps:u.steps,visited:u.visited};if(validSave(v,world)){player=v.position.slice();steps=Number.isSafeInteger(v.steps)&&v.steps>=0?v.steps:0;visits=new Set(v.visited);follow=true;zoom=DEFAULT_CITY_ZOOM;}}catch{saveError='Saving is unavailable; you can still walk.';}
const memoryQuery=typeof location!=='undefined'&&new URLSearchParams(location.search).has('low-memory'),memoryAgent=typeof navigator!=='undefined'?navigator:null,memoryIOS=!!memoryAgent&&(/iPhone|iPad|iPod/.test(memoryAgent.userAgent)||(memoryAgent.platform==='MacIntel'&&memoryAgent.maxTouchPoints>1)),LOW_MEMORY=memoryQuery||memoryIOS||!!(memoryAgent?.deviceMemory&&memoryAgent.deviceMemory<=4);
let cityGuide=null;
// ?fps=60 lifts the phone paint cap for comparison on a real device (default 30).
const phoneBudget=createPhoneBudget({enabled:LOW_MEMORY,paintFPS:/[?&]fps=60(&|$)/.test(location.search)?60:30});
const images=new Map(),imagesByURL=new Map(),pendingImages=new Map(),imageQueue=[];const IMAGE_LOAD_LIMIT=LOW_MEMORY?2:4;let activeImageLoads=0,peakImageLoads=0,joinedImageRequests=0,completedImageLoads=0,decodedImagePixels=0,largestDecodedImage=null;
const IMAGE_LOAD_TIMEOUT_MS=20000;
let imageLoadTimeouts=0,imageLoadRetries=0,lastImageLoadFailure=null;
function drainImageQueue(){
 while(activeImageLoads<IMAGE_LOAD_LIMIT&&imageQueue.length){
  const job=imageQueue.shift(),i=new Image();let settled=false,timer=null;
  activeImageLoads++;peakImageLoads=Math.max(peakImageLoads,activeImageLoads);
  const finish=(error)=>{
   if(settled)return;settled=true;clearTimeout(timer);i.onload=null;i.onerror=null;activeImageLoads--;
   if(error){lastImageLoadFailure={path:job.path,message:error.message};try{i.removeAttribute?.('src');}catch{}job.reject(error);}
   else{const width=i.naturalWidth||i.width,height=i.naturalHeight||i.height,pixels=width*height,entry={path:job.path,width,height,pixels};decodedImagePixels+=pixels;if(!largestDecodedImage||pixels>largestDecodedImage.pixels)largestDecodedImage=entry;completedImageLoads++;window.CWPhoneBoot?.image();job.resolve(i);}
   drainImageQueue();
  };
  // Decode off the main thread before the painting is first drawn: otherwise the first
  // drawImage decodes it synchronously and walking into new streets stutters on phones.
  i.onload=()=>{if(typeof i.decode==='function')i.decode().then(()=>finish(),()=>finish());else finish();};i.onerror=()=>finish(Error('Painting could not load: '+job.path));
  timer=setTimeout(()=>{imageLoadTimeouts++;finish(Error('Painting timed out after 20 seconds: '+job.path));},IMAGE_LOAD_TIMEOUT_MS);
  try{i.src=job.url;}catch(error){finish(error);}
 }
}
function queueImage(path,url){return new Promise((resolve,reject)=>{imageQueue.push({path,url,resolve,reject});drainImageQueue();});}
const retryImage=(p,url)=>queueImageWithRetry(queueImage,p,url,{onRetry:({error})=>{imageLoadRetries++;lastImageLoadFailure={path:p,message:error.message,retrying:true};}});
async function load(p){const url=new URL(p,document.baseURI).href;if(images.has(p))return images.get(p);const other=imagesByURL.get(url);if(other){images.set(p,other);return other;}let pending=pendingImages.get(url);if(pending)joinedImageRequests++;else{pending=retryImage(p,url);pendingImages.set(url,pending);}try{const im=await pending;images.set(p,im);imagesByURL.set(url,im);return im;}finally{if(pendingImages.get(url)===pending)pendingImages.delete(url);}}
// Reused districts can build a smaller copy from an image that is already
// retained by the original district. Only release decoders we own.
const borrowedDensitySources=new WeakSet();
let reusedDensitySources=0;
const halfArt=LOW_MEMORY&&!/[?&]fullart=1(&|$)/.test(location.search)?await fetch('half/index.json?v=1').then(r=>r.ok?r.json():null).catch(()=>null):null;
function loadDensitySource(path){
 const url=new URL(path,document.baseURI).href,retained=imagesByURL.get(url);
 if(retained?.naturalWidth>0){borrowedDensitySources.add(retained);reusedDensitySources++;return retained;}
 const bare=path.split('?')[0],full=halfArt?.[bare],fullLoad=()=>retryImage(path,url);
 if(!full)return fullLoad();
 return retryImage('half/'+bare,new URL('half/'+bare,document.baseURI).href).then(image=>{image.cwFullWidth=full[0];image.cwFullHeight=full[1];return image;},fullLoad);
}
function releaseDensitySource(_,source){
 if(!borrowedDensitySources.has(source))phoneBudget.releaseSource(source);
}
const constructionReleases=[];
function releaseConstructionSource(path,image){if(!LOW_MEMORY)return false;const width=image.naturalWidth||image.width,height=image.naturalHeight||image.height;for(const [key,value]of images)if(value===image){images.delete(key);imagesByURL.delete(new URL(key,document.baseURI).href);}const released=phoneBudget.releaseSource(image);if(released)constructionReleases.push({path,width,height,sourceMiB:width*height*4/1048576});return released;}
const imageLoaderReport=()=>({lowMemory:LOW_MEMORY,ios:memoryIOS,limit:IMAGE_LOAD_LIMIT,timeoutMs:IMAGE_LOAD_TIMEOUT_MS,timeouts:imageLoadTimeouts,retries:imageLoadRetries,lastFailure:lastImageLoadFailure,active:activeImageLoads,queued:imageQueue.length,pending:pendingImages.size,peak:peakImageLoads,completed:completedImageLoads,joined:joinedImageRequests,reusedDensitySources,cached:images.size,decodedMiB:Number((decodedImagePixels*4/1048576).toFixed(1)),largest:largestDecodedImage,...sourceImageResidency(images),constructionReleases});
const cityImageDensity=createCityImageDensity({load,loadSource:loadDensitySource,enabled:LOW_MEMORY,factor:.5,release:releaseDensitySource});
const pathDS='assets/graphics-p17/dolly_sisters/';
window.CWPhoneBoot?.stage('Loading street paintings');
const houseMeta=ds.sprites.filter(x=>x.category==='buildings'&&!/watch|theatre/.test(x.id));
const propNames=['dolly_sisters_decorated_bench','dolly_sisters_round_flower_planter','dolly_sisters_red_striped_stall','dolly_sisters_festival_noticeboard','dolly_sisters_cargo_barrels_and_crates'];
const propMeta=propNames.map(id=>ds.sprites.find(s=>s.sprite_file.replace(/(?:\.exact)?\.(?:png|webp)$/,'').endsWith('/'+id)));
await Promise.all(['assets/paving-coverage-v1/courtyard-ground-v1.webp',...['dark_muddy_street_patch','moss_cracked_cobblestones','small_dirty_puddle'].map(n=>'assets/graphics-p17/shades/sprites/streets/'+n+'.exact.webp'),'assets/campaign-quay-v12/isle_quay_smooth_front_faces.webp','assets/campaign-quay-v12/isle_quay_rounded_coping.webp','assets/paving-coverage-v1/cobbles.webp','assets/paving-coverage-v1/flags.webp','assets/city-v07/watch_whole_building_alternative.webp','assets/city-v07/watch_ground_contact_shadow.exact.webp','assets/city-v07/opera-original-source.webp','assets/lab01-artfix-v02/fountain.webp',...houseMeta.map(h=>pathDS+h.sprite_file),...propMeta.map(p=>pathDS+p.sprite_file),'assets/campaign-quay-v12/river_ankh_silty_water.webp',...[0,1,2,3].map(i=>pathDS+'graphics/terrain/worn-'+i+'.png')].map(load));
window.CWPhoneBoot?.stage('Loading river paintings');
try{
 const riverBase='assets/river-character-v1/',m=await read(riverBase+'manifest.json?v=p21-b28-dense-river');
 const water=await load(riverBase+m.water.file),snags=new Map(await Promise.all([...m.assets,...(m.looseAssets||[]),...(m.reachAssets||[]),...(m.denseAssets||[]),...(m.cornerAssets||[])].map(async a=>[a.id,{image:await load(new URL(a.file,new URL(riverBase,document.baseURI)).href),anchor:a.anchor}])));
 // The river's detail (litter, ripples, snag pockets) is worked out after the game is playable
 // (startRiverDetail); until then it shows the same water and banks without the scattered detail.
 riverAppearance={water,snags,legacy:images.get('assets/campaign-quay-v12/river_ankh_silty_water.webp')};riverPainter.setAppearance(riverAppearance,createRiverOutlinePlan(riverContract));
}catch(e){console.warn('River detail unavailable; retaining original water material',e);}
window.CWPhoneBoot?.stage('Fitting city buildings');
const quayWalls=createQuayWallPainter(riverContract,{face:images.get('assets/campaign-quay-v12/isle_quay_smooth_front_faces.webp'),coping:images.get('assets/campaign-quay-v12/isle_quay_rounded_coping.webp')});
images.delete('assets/campaign-quay-v12/isle_quay_smooth_front_faces.webp');images.delete('assets/campaign-quay-v12/isle_quay_rounded_coping.webp');
const lampMotionPreference=matchMedia('(prefers-reduced-motion: reduce)');
const watchLightAnchors={};const windowLighting=createBakedLighting({staticGroundPools:true,anchors:watchLightAnchors,maxCacheMiB:LOW_MEMORY?12:96,maxDensity:LOW_MEMORY?.75:Infinity});
// Phones draw scenery from ready-made tiles (?tiles=0 / ?tiles=1 override).
// Phones draw at 1x (Mark, 29 Nov 2026: lag). ?sharp=1 restores the old 1.25x.
// ?lite=1 (Mark, 29 Nov 2026, diagnosis): daytime only, no walking townspeople, no carts, softer
// drawing. If this is smooth on a phone, the cut features are where the time goes.
const PHONE_SHARPNESS=/[?&]sharp=1(&|$)/.test(location.search)?1.25:.75;
const TILE_MODE=/[?&]tiles=1(&|$)/.test(location.search)||(LOW_MEMORY&&!/[?&]tiles=0(&|$)/.test(location.search));
let tileFrame=null,sceneTiles=null;
const alphaCache=createAlphaCache();const pixels=alphaCache.pixels;
addEventListener('pagehide',e=>{if(!e.persisted)alphaCache.dispose();});
const objects=[];
function makeSprite(id,im,p,anchor,scale,rect,extra={}){const o={id,im,p,anchor,scale,rect,alpha:pixels(im),...extra};const q=project(p);o.bounds=[q.x-anchor[0]*scale,q.y-anchor[1]*scale,im.width*scale,im.height*scale];return o;}
function addSprite(...args){const o=makeSprite(...args);objects.push(o);return o;}
function addStreetSprites(rows){const staged=rows.map(args=>makeSprite(...cityImageDensity.sprite(args)));objects.push(...staged);return staged;}
addSprite('watch',images.get('assets/city-v07/watch_whole_building_alternative.webp'),base,[101,393],1,[123,127,7,5]);
// Paint is retained unchanged. Two upright affine texture planes register the Opera
// foundation to the exact 9×6 parcel; the join is the source's near vertical corner.

const opera=createOperaTexture(images.get('assets/city-v07/opera-original-source.webp'),{project,release:im=>releaseConstructionSource('assets/city-v07/opera-original-source.webp',im)});addSprite('opera',opera.im,base,opera.anchor,1,[122,141,9,6],{sourceAsset:'opera-source',lightTransform:{maps:opera.registration.planes.map(m=>({...m,v:opera.registration.verticalScale})),anchor:opera.anchor}});
addSprite('fountain',images.get('assets/lab01-artfix-v02/fountain.webp'),local([2.5,5.5]),[768,729],112/900,[128,137,2,2],{cutawayEligible:false,sceneryKind:'street-furniture'});
// One designed quarter, with shared rows and measured human-height doorways.
const quarterCache=new Map();
function quarterSprite(t,w,h,mirror){const id=[t.id,w,h,mirror].join(':');if(quarterCache.has(id))return quarterCache.get(id);const r=registerHouse(t,w,h,mirror),out=document.createElement('canvas');out.width=r.width;out.height=r.height;const c=out.getContext('2d'),im=images.get(t.source);for(const m of r.maps){c.save();c.setTransform(m.a,m.b,0,m.v,m.c+r.anchor[0],m.f+r.anchor[1]);c.beginPath();c.rect(m.start,0,m.end-m.start,t.size[1]);c.clip();c.drawImage(im,0,0);c.restore();}const value={im:out,anchor:r.anchor,doorHeight:r.doorHeight,registration:r};quarterCache.set(id,value);return value;}
const quarterInsertionIndex=objects.length;

const masonryClippedPixels=allBridges.bridges.find(b=>b.edge==='E004').masonryPixelsReceived;
const bridgePainter=new BridgePainter(allBridges,{baseURL:'assets/river-bridges-v1/',onError:()=>tell('Some bridge paintings are loading again. The existing crossing remains walkable.')});
const bankPainter=new GroundPainter({...bankContacts,runtime_files:[]},{baseURL:'assets/river-bridges-v1/',maxDecoded:12,concurrency:1});
function prop(id,index,p,scale,rect){const m=propMeta[index];return addSprite(id,images.get(pathDS+m.sprite_file),local(p),m.anchor_px,scale,rect&&[rect[0]+126,rect[1]+132,rect[2],rect[3]],{cutawayEligible:false,sceneryKind:'street-furniture'});}
prop('bench-west',0,[-4,7],.34,[-5,6,2,2]);prop('bench-east',0,[7,7],.34,[6,6,2,2]);
prop('door-flowers-west',1,[-2.8,-.8],.18,[-3,-5,7,5]);prop('door-flowers-east',1,[2.7,-.8],.18,[-3,-5,7,5]);
prop('flowers-west',1,[-4.5,6.2],.25,[-5,6,2,2]);prop('flowers-east',1,[6.4,6.2],.25,[6,6,2,2]);
prop('market-west',2,[-7,1],.30,[-8,-1,2,3]);prop('market-east',2,[9.5,1],.30,[8,-1,3,3]);
prop('noticeboard',3,[3,-1],.31,[123,127,7,5].map((v,i)=>i<2?v-base[i]:v));
prop('barrels-west',4,[-7,7],.29,[-8,6,2,3]);
// Individual guild receptions use the authored primary doorway at the real saved approach.
const palacePrecinct=await createPalacePrecinct({read,load,addSprites:addStreetSprites,lightAnchors:watchLightAnchors});
let palaceApproach=null;try{palaceApproach=await createPalaceApproach({read,load,addSprites:addStreetSprites,lightAnchors:watchLightAnchors});}catch(error){console.warn('Palace approach kit unavailable; the Palace is unchanged',error);}
const guildLots=data.landmarks.filter(l=>l.guild_exterior);
// Queue independent paintings together; the shared loader still caps decodes at2/4.
// Insert only in authored order, regardless of which request finishes first.
const guildPaintings=await Promise.all(guildLots.map(l=>load(l.guild_exterior.file)));
for(const [index,l]of guildLots.entries()){const g=l.guild_exterior,im=guildPaintings[index];addSprite('guild:'+l.game_id,im,l.engine_approach_xy,g.anchor,1,g.rect,{landmark:l,sourceAsset:'guild:'+l.room_id});}
let countryside=null;if(!/[?&]fields=0(&|$)/.test(location.search))try{countryside=await createCountryside({read,load,addSprites:addStreetSprites,lowMemory:LOW_MEMORY});}catch(error){console.warn('Countryside unavailable',error);}
let squareMarket=null;if(!/[?&]market=0(&|$)/.test(location.search))try{squareMarket=await createSquareMarket({read,load,addSprites:addStreetSprites});}catch(error){console.warn('Square market unavailable',error);}
const landmarkExteriors=await createLandmarkExteriors({read,load:cityImageDensity.deferredImage,addSprites:addStreetSprites,landmarks:data.landmarks,lightAnchors:watchLightAnchors,pixels});
// The low-wall version (city-closed-ground.mjs) was rejected by Mark on 21 Nov 2026; the empty outer ground is
// filled with packed houses instead (city-edge-fill.mjs).
const closedGround=null;
let edgeFill=null;try{edgeFill=await createEdgeFill({read,load:cityImageDensity.deferredImage,addSprites:addStreetSprites,lightAnchors:watchLightAnchors});}catch(error){console.error('Edge fill unavailable; the outer ground stays open',error);}
let newBuildings=null;try{newBuildings=await createNewBuildings({read,load:cityImageDensity.deferredImage,addSprites:addStreetSprites,lightAnchors:watchLightAnchors});}catch(error){console.error('New buildings unavailable',error);}
const guildReplaces=rect=>guildLots.some(l=>{const r=l.guild_exterior.rect;return rect[0]<r[0]+r[2]&&rect[0]+rect[2]>r[0]&&rect[1]<r[1]+r[3]&&rect[1]+rect[3]>r[1];});
// Retain a fail-soft source fallback only for held/unfinished landmark art.
for(let i=0;i<data.landmarks.length;i++){const l=data.landmarks[i];if(l.retired_exterior_placeholder||l.guild_exterior||landmarkExteriors.replaces(l.game_id)||['watch','opera','university','palace'].includes(l.game_id))continue;const r=l.footprint_xywh,cells=rectCells(r).map(engine),xs=cells.map(p=>p[0]),ys=cells.map(p=>p[1]),rect=[Math.min(...xs),Math.min(...ys),r[3],r[2]],h=houseMeta[i%houseMeta.length],scale=Math.min(1.2,(r[2]+r[3])*25/h.size_px[0]);addSprite('landmark:'+l.game_id,images.get(pathDS+h.sprite_file),[rect[0]+rect[2]-1,rect[1]+rect[3]-1],h.anchor_px,scale,rect,{landmark:l,sourceAsset:'legacy:'+h.id});}
let docksideBuildings=null;try{docksideBuildings=await createDocksideBuildings({read,load:cityImageDensity.deferredImage,addSprites:addStreetSprites,landmarks:data.landmarks});}catch(error){console.error('Dockside paintings unavailable; existing warehouse and shack retained',error);}
let docksideExtension=null;try{docksideExtension=await createDocksideBuildings({read,load:cityImageDensity.deferredImage,addSprites:addStreetSprites,landmarks:data.landmarks,manifestPath:'assets/dockside-003/manifest.json'});}catch(error){console.error('Dock extension unavailable; original dock plots retained',error);}
const roofObjects=roofs.parcels.filter(r=>{const [x,y,w,h]=r.xywh,ex=224-y-h+1,ey=x,[qx,qy,qw,qh]=quarter.bounds;const [ix,iy,iw,ih]=infill.bounds;const outsideQuarter=ex+h<qx||ex>qx+qw||ey+w<qy||ey>qy+qh,outsideInfill=ex+h<ix||ex>ix+iw||ey+w<iy||ey>iy+ih;const nearBridge=allBridges.bridges.some(b=>ex<b.anchor[0]+b.width/2+3&&ex+h>b.anchor[0]-b.width/2-3&&ey<b.anchor[1]+b.length+3&&ey+w>b.anchor[1]-3);return outsideQuarter&&outsideInfill&&!nearBridge&&!riverPainter.coversScenery([ex,ey,h,w]);}).map((r,i)=>{const [x,y,w,h]=r.xywh,rect=[224-y-h+1,x,h,w],m=houseMeta[(i*7+Math.floor(i/9))%houseMeta.length],im=images.get(pathDS+m.sprite_file),scale=Math.min(1.3,(w+h)*28/(im.width-20)),p=[rect[0]+rect[2]-1,rect[1]+rect[3]-1],q=project(p);return {id:'roof:'+i,sourceAsset:'legacy:'+m.id,rect,p,im,anchor:m.anchor_px,scale,alpha:pixels(im),bounds:[q.x-m.anchor_px[0]*scale,q.y-m.anchor_px[1]*scale,im.width*scale,im.height*scale]};});
window.CWPhoneBoot?.stage('Fitting University and neighbourhoods');
let universityStreets=null,palaceB=null;
const cityReview=new URLSearchParams(location.search);
if([null,'b'].includes(cityReview.get('palace-receiver'))&&!cityReview.has('uu-before')&&cityReview.get('frontage')!=='previous'){
 try{palaceB=await loadPalaceBReceiver({read,load,createCanvas:()=>document.createElement('canvas')});}catch(e){console.error('Palace B unavailable; retaining original geography',e);}
}
try{
 if(!cityReview.has('uu-before')){
  const readStreets=palaceB?(path=>path.startsWith('assets/uu-streets-v18/manifest.json?')?Promise.resolve(palaceB.homes):read(path)):read;
  universityStreets=await createUniversityStreets({read:readStreets,load,loadScenery:cityImageDensity.deferredImage,addSprites:addStreetSprites,imageDensity:cityImageDensity});
 }
}catch(e){palaceB=null;console.error('University street scenery unavailable',e);}
if(palaceB&&universityStreets){
 const id='PALACE-MAIN-RANGE-v2';
 // The approved main block (20 Nov 2026) replaces the composed range drawing at the same foundation.
 let block=null;try{block=await loadPalaceMainBlock({read,load});}catch(error){console.error('Palace main block unavailable; keeping the composed range',error);}
 const palace=block?addSprite(id,block.im,block.p,block.anchor,block.scale,palaceB.rect,{sourceAsset:id,sceneryKind:'palace-range',nightEmission:block.emission}):addSprite(id,palaceB.im,palaceB.p,palaceB.anchor,1,palaceB.rect,{sourceAsset:id,sceneryKind:'palace-range',nightEmission:palaceB.nightEmission});
 palace.roofHidden=block?{...palace,im:block.walls,alpha:pixels(block.walls),nightEmission:block.emission}:{...palace,...palaceB.roofHidden};
 // Reveal backing ground inside actor-local windows; retain the complete Palace outside.
 palace.actorFootCutaway={groundOnly:true,width:48,heightFactor:1.15,centerHeight:.25};
 watchLightAnchors[id]=block?[]:palaceB.anchors;
}
let shadesStreets=null;
try{shadesStreets=await createShadesStreets({read,load:cityImageDensity.deferredImage,addSprites:addStreetSprites,imageDensity:cityImageDensity,enabled:!new URLSearchParams(location.search).has('shades-before')});}catch(e){console.error('Shades street scenery unavailable; retaining original roofs',e);}
let mate481S007=null;try{mate481S007=await createMate481S007({read,load:cityImageDensity.deferredImage,addSprites:addStreetSprites,lightAnchors:watchLightAnchors});}catch(error){console.error('S007 rejected; retained roofs remain',error);}
let mate481S008=null;try{mate481S008=await createMate481S008({read,load:cityImageDensity.deferredImage,addSprites:addStreetSprites,lightAnchors:watchLightAnchors});}catch(error){console.error('S008 rejected; retained roofs remain',error);}
let mate481S009=null;try{mate481S009=await createMate481S009({read,load:cityImageDensity.deferredImage,addSprites:addStreetSprites,lightAnchors:watchLightAnchors});}catch(error){console.error('S009 rejected; retained roofs remain',error);}
let mate481S015=null;try{mate481S015=await createMate481S015({read,load:cityImageDensity.deferredImage,addSprites:addStreetSprites,lightAnchors:watchLightAnchors});}catch(error){console.error('S015 rejected; retained roofs remain',error);}
let mate481S016=null;try{mate481S016=await createMate481S016({read,load:cityImageDensity.deferredImage,addSprites:addStreetSprites,lightAnchors:watchLightAnchors});}catch(error){console.error('S016 rejected; retained roofs remain',error);}
let mate481S017=null;try{mate481S017=await createMate481S017({read,load:cityImageDensity.deferredImage,addSprites:addStreetSprites,lightAnchors:watchLightAnchors});}catch(error){console.error('S017 rejected; retained roofs remain',error);}
let mate481S020=null;try{mate481S020=await createMate481S020({read,load:cityImageDensity.deferredImage,addSprites:addStreetSprites,lightAnchors:watchLightAnchors});}catch(error){console.error('S020 rejected; retained roofs remain',error);}
let mate481S021=null;try{mate481S021=await createMate481S021({read,load:cityImageDensity.deferredImage,addSprites:addStreetSprites,lightAnchors:watchLightAnchors});}catch(error){console.error('S021 rejected; retained roofs remain',error);}
let mate481S022=null;try{mate481S022=await createMate481S022({read,load:cityImageDensity.deferredImage,addSprites:addStreetSprites,lightAnchors:watchLightAnchors});}catch(error){console.error('S022 rejected; retained roofs remain',error);}
let sectionS013=null;try{sectionS013=await createSectionS013({read,load:load,addSprites:addStreetSprites,lightAnchors:watchLightAnchors});}catch(error){console.error('S013 rejected; retained roofs remain',error);}
let sectionS014=null;try{sectionS014=await createSectionS014({read,load:load,addSprites:addStreetSprites,lightAnchors:watchLightAnchors});}catch(error){console.error('S014 rejected; retained roofs remain',error);}
let sectionS025=null;try{sectionS025=await createSectionS025({read,load:load,addSprites:addStreetSprites,lightAnchors:watchLightAnchors});}catch(error){console.error('S025 rejected; retained roofs remain',error);}
let sectionS044=null;try{sectionS044=await createSectionS044({read,load:load,addSprites:addStreetSprites,lightAnchors:watchLightAnchors});}catch(error){console.error('S044 rejected; retained roofs remain',error);}
let sectionS028=null;try{sectionS028=await createSectionS028({read,load:load,addSprites:addStreetSprites,lightAnchors:watchLightAnchors});}catch(error){console.error('S028 rejected; retained roofs remain',error);}
let sectionS032=null;try{sectionS032=await createSectionS032({read,load:load,addSprites:addStreetSprites,lightAnchors:watchLightAnchors});}catch(error){console.error('S032 rejected; retained roofs remain',error);}
let sectionS038=null;try{sectionS038=await createSectionS038({read,load:load,addSprites:addStreetSprites,lightAnchors:watchLightAnchors});}catch(error){console.error('S038 rejected; retained roofs remain',error);}
let sectionS045=null;try{sectionS045=await createSectionS045({read,load:load,addSprites:addStreetSprites,lightAnchors:watchLightAnchors});}catch(error){console.error('S045 rejected; retained roofs remain',error);}
const e031ReturnedDoorReveal=sectionS025&&sectionS044?createDoorGroundReveal('E031',[...sectionS025.data.buildings,...sectionS044.data.buildings]):()=>[];
let mate481S006=null;try{mate481S006=await createMate481S006({read,load:cityImageDensity.deferredImage,addSprites:addStreetSprites,lightAnchors:watchLightAnchors});}catch(error){console.error('S006 unavailable; retained roofs remain',error);}
let mate481S005=null;try{mate481S005=await createMate481S005({read,load:cityImageDensity.deferredImage,addSprites:addStreetSprites,lightAnchors:watchLightAnchors});}catch(error){console.error('S005 unavailable; retained roofs remain',error);}
let mate481S004=null;try{mate481S004=await createMate481S004({read,load:cityImageDensity.deferredImage,addSprites:addStreetSprites,lightAnchors:watchLightAnchors});}catch(error){console.error('S004 unavailable; retained roofs remain',error);}
let mate481S003=null;try{mate481S003=await createMate481S003({read,load:cityImageDensity.deferredImage,addSprites:addStreetSprites,lightAnchors:watchLightAnchors});}catch(error){console.error('S003 unavailable; retained roofs remain',error);}
let mate481S002=null;try{mate481S002=await createMate481S002({read,load:cityImageDensity.deferredImage,addSprites:addStreetSprites,lightAnchors:watchLightAnchors});}catch(error){console.error('S002 unavailable; retained roofs remain',error);}
let ankhNorthHouses=null;try{ankhNorthHouses=await createAnkhNorthHouses({read,load:cityImageDensity.image,addSprites:addStreetSprites,lightAnchors:watchLightAnchors});}catch(error){console.error('Ankh north unique houses unavailable; retained roofs remain',error);}
let docksideHouses=null;try{docksideHouses=await createDocksideHouses({read,load:cityImageDensity.image,addSprites:addStreetSprites,lightAnchors:watchLightAnchors});}catch(error){console.error('Dockside unique houses unavailable; retained roofs remain',error);}
for(const group of [docksideBuildings,docksideExtension,docksideHouses])if(group)registerDocksideWindowPasses(group.objects,watchLightAnchors);
let sectionS011=null;try{sectionS011=await createSectionS011({read,load,addSprites:addStreetSprites,lightAnchors:watchLightAnchors});}catch(error){console.error('S011 unavailable; original premises retained',error);}
let sectionS010=null;try{sectionS010=await createSectionS010({read,load,addSprites:addStreetSprites,lightAnchors:watchLightAnchors});}catch(error){console.error('S010 unavailable; original premises retained',error);}
// The four S012 paintings remain in the scene for day and night cutaways.
// On memory-constrained devices retain their exact-size pixels, independent
// of the decoder's HTMLImageElement lifetime.
const s012Paintings=createCityImageDensity({load,loadSource:loadDensitySource,enabled:LOW_MEMORY,factor:1,release:releaseDensitySource});
let sectionS012=null;try{sectionS012=await createSectionS012({read,load:s012Paintings.image,addSprites:addStreetSprites,lightAnchors:watchLightAnchors});}catch(error){console.error('S012 unavailable; original premises retained',error);}
let sectionParkLane=null;
try{
 sectionParkLane=await createSectionParkLane({
  read,load:cityImageDensity.image,addSprites:addStreetSprites,lightAnchors:watchLightAnchors
 });
}catch(error){console.error('Park Lane rejected; retained roofs remain',error);}
let sectionCunning=null;
try{
 sectionCunning=await createSectionCunning({
  read,load:cityImageDensity.image,addSprites:addStreetSprites,lightAnchors:watchLightAnchors
 });
}catch(error){console.error('Cunning Artificers rejected; retained roofs remain',error);}
let sectionS055Reuse=null;
try {
 sectionS055Reuse=await createSectionS055Reuse({read,load:cityImageDensity.image,addSprites:addStreetSprites,lightAnchors:watchLightAnchors});
} catch(error) {console.error('S055 rejected; retained roofs remain',error);}
let sectionS054Reuse=null;
try {
 sectionS054Reuse=await createSectionS054Reuse({read,load:cityImageDensity.image,addSprites:addStreetSprites,lightAnchors:watchLightAnchors});
} catch(error) {console.error('S054 rejected; retained roofs remain',error);}
let sectionS030S031Reuse=null;
try {
 sectionS030S031Reuse=await createSectionS030S031Reuse({read,load:cityImageDensity.image,addSprites:addStreetSprites,lightAnchors:watchLightAnchors});
} catch(error) {console.error('S030/S031 rejected; retained roofs remain',error);}
let sectionS035Reuse=null;
try {
 sectionS035Reuse=await createSectionS035Reuse({read,load:cityImageDensity.image,addSprites:addStreetSprites,lightAnchors:watchLightAnchors});
} catch(error) {console.error('S035 rejected; retained roofs remain',error);}
let sectionS037Reuse=null;
try {
 sectionS037Reuse=await createSectionS037Reuse({read,load:cityImageDensity.image,addSprites:addStreetSprites,lightAnchors:watchLightAnchors});
} catch(error) {console.error('S037 rejected; retained roofs remain',error);}
let sectionS052Reuse=null;
try {
 sectionS052Reuse=await createSectionS052Reuse({
  read,load:cityImageDensity.image,addSprites:addStreetSprites,lightAnchors:watchLightAnchors
 });
} catch(error) {console.error('S052 rejected; retained roofs remain',error);}
let smallGods=null;
try {
 smallGods=await createSmallGodsFrontage({read,load:cityImageDensity.image,addSprites:addStreetSprites,lightAnchors:watchLightAnchors});
} catch(error) {console.warn('Small Gods frontage rejected; existing ground retained',error);}
let sectionS036Reuse=null;
try {
 sectionS036Reuse=await createSectionS036Reuse({
  read,load:cityImageDensity.image,addSprites:addStreetSprites,lightAnchors:watchLightAnchors
 });
} catch(error) {console.error('S036 rejected; retained roofs remain',error);}
let e025Receiver=null;
try {
 e025Receiver=await createE025Receiver({read,load:cityImageDensity.image,addSprites:addStreetSprites,lightAnchors:watchLightAnchors});
} catch(error) {console.warn('E025 candidate rejected; cleared plots retained',error);}
let sectionS041Reuse=null;
try {
 sectionS041Reuse=await createSectionS041Reuse({
  read,load:cityImageDensity.image,addSprites:addStreetSprites,lightAnchors:watchLightAnchors
 });
} catch(error) {console.error('S041 rejected; retained roofs remain',error);}
let sectionS048Reuse=null;
try {
 sectionS048Reuse=await createSectionS048Reuse({
  read,load:cityImageDensity.image,addSprites:addStreetSprites,lightAnchors:watchLightAnchors
 });
} catch(error) {console.error('S048 rejected; retained roofs remain',error);}
let sectionS039Reuse=null;
try {
 sectionS039Reuse=await createSectionS039Reuse({
  read,load:cityImageDensity.image,addSprites:addStreetSprites,lightAnchors:watchLightAnchors
 });
} catch(error) {console.error('S039 rejected; retained roofs remain',error);}
let sectionS042Reuse=null;
try {
 sectionS042Reuse=await createSectionS042Reuse({
  read,load:cityImageDensity.image,addSprites:addStreetSprites,lightAnchors:watchLightAnchors
 });
} catch(error) {console.error('S042 rejected; retained roofs remain',error);}
let sectionS043Reuse=null;
try {
 sectionS043Reuse=await createSectionS043Reuse({read,load:cityImageDensity.image,addSprites:addStreetSprites,lightAnchors:watchLightAnchors});
} catch(error) {console.error('S043 rejected; retained roofs remain',error);}
let sectionS040Reuse=null;
try {
 sectionS040Reuse=await createSectionS040Reuse({read,load:cityImageDensity.image,addSprites:addStreetSprites,lightAnchors:watchLightAnchors});
} catch(error) {console.error('S040 rejected; retained roofs remain',error);}
let sectionS057Reuse=null;
try {
 sectionS057Reuse=await createSectionS057Reuse({read,load:cityImageDensity.image,addSprites:addStreetSprites,lightAnchors:watchLightAnchors});
} catch(error) {console.error('S057 rejected; retained roofs remain',error);}
let sectionS059Reuse=null;
try {
 sectionS059Reuse=await createSectionS059Reuse({read,load:cityImageDensity.image,addSprites:addStreetSprites,lightAnchors:watchLightAnchors});
} catch(error) {console.error('S059 rejected; retained roofs remain',error);}
let sectionS061Reuse=null;
try {
 sectionS061Reuse=await createSectionS061Reuse({read,load:cityImageDensity.image,addSprites:addStreetSprites,lightAnchors:watchLightAnchors});
} catch(error) {console.error('S061 rejected; retained roofs remain',error);}
let dimwellWorkshop=null;try{dimwellWorkshop=await createDimwellWorkshop({load:cityImageDensity.image,addSprites:addStreetSprites});}catch(e){console.error('Dimwell workshop unavailable; retaining legacy parcel',e);}
let e043Premise=null;try{e043Premise=await createE043Premise({load:cityImageDensity.image,addSprites:addStreetSprites});}catch(e){console.error('E043 premise unavailable; retaining legacy parcel 540',e);}
let e043Premise002=null;try{e043Premise002=await createE043Premise002({load:cityImageDensity.image,addSprites:addStreetSprites});}catch(e){console.error('E043 premise 002 unavailable; retaining legacy parcel 539',e);}
let e043Premise003=null;try{e043Premise003=await createE043Premise003({load:cityImageDensity.image,addSprites:addStreetSprites});}catch(e){console.error('E043 premise 003 unavailable; retaining legacy parcel 541',e);}
const parcelStartupLoad=createStartupImageBatch(load,PARCEL_STARTUP_PATHS);
let parcel562=null;try{parcel562=await createParcel562Premise({load:parcelStartupLoad,addSprites:addStreetSprites,lightAnchors:watchLightAnchors});}catch(e){console.error('Parcel562 artwork unavailable; retaining original representation',e);}
let parcel582=null;try{parcel582=await createParcel582Premise({load:parcelStartupLoad,addSprites:addStreetSprites,lightAnchors:watchLightAnchors});}catch(e){console.error('Parcel582 artwork unavailable; retaining original representation',e);}
let parcel583=null;try{parcel583=await createParcel583Premise({load:parcelStartupLoad,addSprites:addStreetSprites,lightAnchors:watchLightAnchors});}catch(e){console.error('Parcel583 artwork unavailable; retaining original representation',e);}
let parcel591=null;try{parcel591=await createParcel591Premise({load:parcelStartupLoad,addSprites:addStreetSprites,lightAnchors:watchLightAnchors});}catch(e){console.error('Parcel591 artwork unavailable; retaining original representation',e);}
let parcel613=null;try{parcel613=await createParcel613Premise({load:parcelStartupLoad,addSprites:addStreetSprites,lightAnchors:watchLightAnchors});}catch(e){console.error('Parcel613 artwork unavailable; retaining original representation',e);}
let parcel568=null;try{parcel568=await createParcel568Premise({load:parcelStartupLoad,addSprites:addStreetSprites,lightAnchors:watchLightAnchors});}catch(e){console.error('Parcel568 artwork unavailable; retaining original representation',e);}
let parcel569=null;try{parcel569=await createParcel569Premise({load:parcelStartupLoad,addSprites:addStreetSprites,lightAnchors:watchLightAnchors});}catch(e){console.error('Parcel569 artwork unavailable; retaining original representation',e);}
let parcel570=null;try{parcel570=await createParcel570Premise({load,addSprites:addStreetSprites,lightAnchors:watchLightAnchors,release:releaseConstructionSource});}catch(e){console.error('Parcel570 artwork unavailable; retaining original representation',e);}
let parcel590=null;try{parcel590=await createParcel590Premise({load:parcelStartupLoad,addSprites:addStreetSprites,lightAnchors:watchLightAnchors});}catch(e){console.error('Parcel590 artwork unavailable; retaining original representation',e);}
let e045Workshop=null;try{e045Workshop=await createE045WorkshopReceiver({read,load,addSprites:addStreetSprites,lightAnchors:watchLightAnchors});}catch(error){console.error('E045 workshop receiver unavailable; current ground retained',error);}
let e045Pair=null;try{e045Pair=await createE045PairReceiver({read,load,addSprites:addStreetSprites,lightAnchors:watchLightAnchors,release:releaseConstructionSource});}catch(error){console.error('E045 pair receiver unavailable; current scene retained',error);}
let e046P03=null;try{e046P03=await createE046P03Receiver({read,load,addSprites:addStreetSprites,lightAnchors:watchLightAnchors});}catch(error){console.error('E046 P03 receiver unavailable; current scene retained',error);}
let e046P04P05=null;try{e046P04P05=await createE046P04P05Receiver({read,load,addSprites:addStreetSprites,lightAnchors:watchLightAnchors,release:releaseConstructionSource});}catch(error){console.error('E046 P04/P05 receiver unavailable; roofs 563/564 retained',error);}
let e046P06=null;try{e046P06=await createE046P06({load,addSprites:addStreetSprites,lightAnchors:watchLightAnchors,release:releaseConstructionSource});}catch(error){console.error('E046 P06 receiver unavailable; parcel663/roof566 retained',error);}
const hideParkArt=await createHidePark({read,load,addSprites:addStreetSprites,lightAnchors:watchLightAnchors});
let hideParkPremises=null;try{hideParkPremises=await createHideParkPremises({read,load,addSprites:addStreetSprites,lightAnchors:watchLightAnchors});}catch(error){console.error('Hide Park premises unavailable; existing public ground retained',error);}
let hideParkNorth=null;try{hideParkNorth=await createHideParkNorth({read,load,addSprites:addStreetSprites,lightAnchors:watchLightAnchors});}catch(error){console.error('Hide Park north block unavailable; existing public ground retained',error);}
let e045Premise=null;try{e045Premise=await createE045Premise({load,addSprites:addStreetSprites});}catch(e){console.error('E045 house unavailable; retaining parcel631',e);}
let e045Premise002=null;try{e045Premise002=await createE045Premise002({load,addSprites:addStreetSprites});}catch(e){console.error('E045 russet house unavailable; retaining parcel658',e);}
let e045West=null;try{e045West=await createE045WestReceiver({read,load,addSprites:addStreetSprites,lightAnchors:watchLightAnchors});}catch(error){console.warn('E045 west infill unavailable; current ground retained',error);}
let e043Premise004=null;try{e043Premise004=await createE043Premise004({load:cityImageDensity.image,addSprites:addStreetSprites});}catch(e){console.error('E043 premise 004 unavailable; retaining legacy parcel 518',e);}
let wharfingerStreets=null;try{wharfingerStreets=await createWharfingerStreets({read,load:cityImageDensity.deferredImage,addSprites:addStreetSprites});}catch(e){console.error('Wharfinger section unavailable; retaining both original parcels',e);}
let wharfingerExtension=null;try{wharfingerExtension=await createWharfingerStreets({read,load:cityImageDensity.deferredImage,addSprites:addStreetSprites,manifestPath:'assets/wharfinger-002/manifest.json'});}catch(e){console.error('Wharfinger extension unavailable; retaining its original parcels',e);}
let wharfingerEast=null;try{wharfingerEast=await createWharfingerStreets({read,load:cityImageDensity.deferredImage,addSprites:addStreetSprites,manifestPath:'assets/wharfinger-003/manifest.json'});}catch(e){console.error('Wharfinger east range unavailable; retaining its original parcels',e);}
let wharfingerWest=null;try{wharfingerWest=await createWharfingerStreets({read,load:cityImageDensity.deferredImage,addSprites:addStreetSprites,manifestPath:'assets/wharfinger-004/manifest.json'});}catch(e){console.error('Wharfinger west frontage unavailable; retaining its original parcels',e);}
let wharfingerRear=null;try{wharfingerRear=await createWharfingerStreets({read,load:cityImageDensity.deferredImage,addSprites:addStreetSprites,manifestPath:'assets/wharfinger-005/manifest.json'});}catch(e){console.error('Wharfinger rear range unavailable; retaining its original parcels',e);}
let wharfingerRange=null;try{wharfingerRange=await createWharfingerStreets({read,load:cityImageDensity.deferredImage,addSprites:addStreetSprites,manifestPath:'assets/wharfinger-006/manifest.json'});}catch(e){console.error('Wharfinger service range unavailable; retaining its original parcels',e);}
let watchNeighbourhood=null;try{watchNeighbourhood=await createWatchNeighbourhood({read,load:cityImageDensity.deferredImage,addSprites:addStreetSprites,lightAnchors:watchLightAnchors});}catch(e){console.error('Watch section unavailable; retaining both original lots',e);}
let watchFrontageExtension=null;try{watchFrontageExtension=await createWatchNeighbourhood({read,load:cityImageDensity.deferredImage,addSprites:addStreetSprites,lightAnchors:watchLightAnchors,manifestPath:'assets/watch-streets-v2/manifest.json'});}catch(e){console.error('Watch adjoining pair unavailable; retaining its original lots and first completed section',e);}
let watchIndividualHouses=null;try{watchIndividualHouses=await createWatchNeighbourhood({read,load:cityImageDensity.deferredImage,addSprites:addStreetSprites,lightAnchors:watchLightAnchors,manifestPath:'assets/watch-streets-v3/manifest.json'});}catch(e){console.error('Individual Watch houses unavailable; retaining their original lots and completed sections',e);}
let watchFourthHouses=null;try{watchFourthHouses=await createWatchNeighbourhood({read,load:cityImageDensity.deferredImage,addSprites:addStreetSprites,lightAnchors:watchLightAnchors,manifestPath:'assets/watch-streets-v4/manifest.json'});}catch(e){console.error('Watch fourth section unavailable; retaining original lots',e);}
let watchCourtyardHouses=null;try{watchCourtyardHouses=await createWatchNeighbourhood({read,load:cityImageDensity.deferredImage,addSprites:addStreetSprites,lightAnchors:watchLightAnchors,manifestPath:'assets/watch-streets-v5/manifest.json'});}catch(e){console.error('Watch courtyard unavailable; retaining all original courtyard lots',e);}
let watchRemainingHouses=null;try{watchRemainingHouses=await createWatchNeighbourhood({read,load:cityImageDensity.deferredImage,addSprites:addStreetSprites,lightAnchors:watchLightAnchors,manifestPath:'assets/watch-streets-v6/manifest.json'});}catch(e){console.error('Watch final section unavailable; retaining all seventeen original lots',e);}
const n568Receiver=await createN568Layered({load:(name,json)=>json?read('assets/e045-n568/'+name):load('assets/e045-n568/'+name),createCanvas:()=>document.createElement('canvas'),addSprites:addStreetSprites,lightAnchors:watchLightAnchors});
const s569Receiver=await createS569Layered({load:name=>load('assets/e045-s569/'+name),createCanvas:()=>document.createElement('canvas'),addSprites:addStreetSprites,lightAnchors:watchLightAnchors});
// Build legacy canvases only after replacement setup has succeeded or failed.
const quarterFallbacks=[];
const activeQuarterLots=[...quarter.lots,...infill.lots].filter(lot=>![watchNeighbourhood,watchFrontageExtension,watchIndividualHouses,watchFourthHouses,watchCourtyardHouses,watchRemainingHouses].some(group=>group?.replaces(lot.id)));
// Retired template paintings must not gate a city that uses their replacements.
await Promise.all([...new Set(activeQuarterLots.map(lot=>quarter.templates.find(t=>t.id===lot.template).source))].map(load));
for(const lot of activeQuarterLots){const t=quarter.templates.find(t=>t.id===lot.template),[x,y,w,h]=lot.rect,b=quarterSprite(t,w,h,lot.mirror);quarterFallbacks.push(makeSprite(lot.id,b.im,[x,y],b.anchor,1,lot.rect,{quarter:true,doorHeight:b.doorHeight,block:lot.block,extension:infill.lots.includes(lot),sourceAsset:'quarter:'+t.id,lightTransform:{maps:b.registration.maps,anchor:b.registration.anchor}}));}
objects.splice(quarterInsertionIndex,0,...quarterFallbacks);
window.CWPhoneBoot?.stage('Preparing campus and street lamps');
const universityCampus=await createUniversityCampus({read,load,loadScenery:cityImageDensity.image,addSprites:addStreetSprites});
let cityStreetLamps=null;try{cityStreetLamps=await createStreetLampNetwork({read,load,addSprites:addStreetSprites,lightAnchors:watchLightAnchors});}catch(e){console.error('City lamp extension unavailable; retaining existing fixtures',e);}
function blockedModal(){return !!window.CWRecruitmentPending||!!window.CW_P20_INPUT_BLOCKED||!!document.querySelector('dialog[open],.cw-oath')||document.querySelector('.cw-music-panel')?.hidden===false;}
function tell(t){const node=$('city-message');if(node.textContent!==t)node.textContent=t;}
function canEnterDoor(d){return !d.held&&!!(window.CWP21Game?window.CWP21Game.canEnter(d):d.legacy_binding?.legacy_interior_key);}
const sceneProfileParams=new URLSearchParams(location.search);
const sceneBaseline=sceneProfileParams.get('sceneProfile')==='baseline';
const sceneAudit=sceneProfileParams.get('sceneProfile')==='audit';
let nearbyDoorIndex=null,nearbyDoorCount=0;
function nearDoor(){
 if(sceneBaseline||!nearbyDoorIndex||nearbyDoorCount!==world.doors.size)
  return [...world.doors.values()].filter(d=>!d.held&&distance(player,d.position)<=.1).sort((a,b)=>distance(player,a.position)-distance(player,b.position))[0];
 const {x,y}=project(player);
 return nearestCachedDoor(nearbyDoorIndex,player,x,y);
}
function nearestCachedDoor(index,player,x,y){
 // .1 world units project to at most 28*sqrt(2)*.1 horizontally and
 // 14*sqrt(2)*.1 vertically. Both bounds are conservatively rounded up.
 let nearest,best=Infinity;
 for(const {door} of index.query([x-4,y-2,x+4,y+2])){
  if(door.held)continue;
  const meters=distance(player,door.position);
  if(meters<=.1&&meters<best){nearest=door;best=meters;}
 }
 return nearest;
}
function atDimwellWorkshop(radius=1.2){return !!dimwellWorkshop&&distance(player,dimwellWorkshop.landing)<radius;}
function update(){const d=nearDoor(),atDimwell=atDimwellWorkshop();if(d)visits.add(d.game_id);const edge=world.edges.get(player[2]);const street=cityLocationLabel(edge,world.doors,player),place=atDimwell?dimwellWorkshop.locationLabel:d?.name;$('city-location').textContent=place&&place!==street?street+' · '+place:street;$('city-position').textContent=`${steps} steps · ${tapPlanner?.pending()?'Planning route…':route.length?'Walking…':'Drag to walk · tap for route'} · ${Math.round(zoom*100)}%`;$('city-progress').textContent=`Places ${visits.size}/${[...world.doors.values()].filter(d=>!d.held).length}`;$('city-use').textContent=d?(canEnterDoor(d)?'Enter '+d.name:'Examine '+d.name):distance(player,npc)<=2?'Talk to Sergeant Colon':player[2]==='E004'?"Cross Pon's Bridge":'Walk to Watch';canvas.dataset.position=stateKey(player);canvas.dataset.npc=stateKey(npc);canvas.dataset.steps=String(steps);canvas.dataset.blocked=String(blocked);canvas.dataset.walkCells=String(world.members.size);canvas.dataset.visits=[...visits].join(',');canvas.dataset.route=String(route.length);window.CWP21Game?.refresh();if(atDimwell&&!nearDoor()?.shop_key)$('city-use').textContent='Inspect cobbler workshop';}
const streetLifeHomeMembers=new Map([...world.members].map(([k,v])=>[k,new Set(v)]));
// Locked beats (cw-beats.mjs): the partner turns you back from districts above your rank.
const beats=createBeats({player:()=>{try{return freeWalk.foot()||player;}catch{return player;}},tell:m=>tell(m),onBump:m=>{try{stopMapTravel();}catch{}tell(m);}});window.CWBeats=beats;
const SHOW_ROUTE_LINE=/[?&]routeline=1(&|$)/.test(location.search);
const streetOccupied=s=>key(s.slice(0,2))===key(npc.slice(0,2))||!!window.CWCityCarts?.occupied(s)||beats.blocked(s);
// Carts, Colon and passers-by are moving obstacles. A route search that treats them as walls fails
// whenever one stands in a narrow lane (the docks, a bridge), so a walk the player chose falls back to
// the route past them and the walker waits for the way to clear (holdForPassing) before re-planning.
let routeBlocked=null,routePursuit=false;
function streetPathPast(p,e){return streetPath(world,player,p,e,{occupied:streetOccupied})||streetPath(world,player,p,e);}
function holdForPassing(now){if(routePursuit)return false;const at=key(player.slice(0,2));if(routeBlocked?.at!==at)routeBlocked={at,since:now,replans:0};if(now-routeBlocked.since<2500)return true;routeBlocked.since=now;if(++routeBlocked.replans>4){route=[];tapRouteGoal=null;tapRouteMeta=null;tell('The way is blocked. Choose another open point.');return true;}return false;}
function nav(p,e,options={}){const startFoot=freeWalk.foot();stopMapTravel({keepTracking:!!options.pursuit});if(!options.pursuit)window.CWP21Game?.cancelPursuitTracking?.();// Walks chosen from menus and buttons are planned in the background like map taps: the full
// search took 1.3 s on a desktop (several on a phone) and froze the game. Pursuits keep the
// immediate search (short routes, re-planned every few steps).
if(!options.pursuit&&!options.tapPoint&&!options.immediate){route=[];routePursuit=false;if(tapRoute(p,e,{quiet:!!options.quiet,keepMessage:true,pendingMessage:options.quiet?undefined:'Walking to the selected point. Drag anywhere to take control.'}))return true;}
const r=options.tapPoint?streetTapPath(world,player,options.tapPoint,{zoom:options.tapZoom??zoom,occupied:streetOccupied}):streetPathPast(p,e);if(r===null){blocked++;tell(!world.members.has(key(p))&&!world.wet(p)&&!world.solid.has(key(p))?'You cannot walk on that ground yet. Choose a path, courtyard or open verge.':'No open route reaches that point. Walls, water and closed gates block the way.');update();return false;}if(r.length&&startFoot){characterPainter.routeFrom(player,startFoot,'player',performance.now());freeWalk.clear();}route=r;routeBlocked=null;routePursuit=!!options.pursuit;routeNotice=!options.quiet&&!options.pursuit;lastMove=-Infinity;routeStepMS=WALK_STEP_MS;follow=true;if(!options.quiet)tell(r.length?'Walking to the selected point. Drag anywhere to take control.':'You are at the approach.');update();return true;}
const streetStepper=createStreetStepper(world,{stepMS:WALK_STEP_MS,screenSpeed:true,occupied:streetOccupied});
function tapRoute(p,e,options={}){
 if(document.hidden||blockedModal())return false;
 const startFoot=freeWalk.foot();stopMapTravel();
 return tapPlanner.start({target:p,edge:e,tapPoint:options.tapPoint,zoom:options.tapZoom??zoom,meta:{point:p.slice(0,2),startFoot,quiet:!!options.quiet,notice:options.notice??!options.quiet,arrivalMessage:options.arrivalMessage,failureMessage:options.failureMessage,errorMessage:options.errorMessage,keepMessage:!!options.keepMessage}})&&(follow=true,!options.quiet&&tell(options.pendingMessage||'Planning a route. Drag anywhere to take control.'),update(),true);
}
function serviceRoute(p,e,name='this shop'){
 return tapRoute(p,e,{pendingMessage:'Finding a route to '+name+'. Drag anywhere to take control.',arrivalMessage:'Walking to '+name+'. Drag anywhere to take control.',failureMessage:'No open route reaches '+name+'. Walls, water and closed gates block the way.',errorMessage:'The route to '+name+' could not finish. Choose another shop or walk manually.'});
}

let lastBlockedNotice=-Infinity;
function step(dx,dy){if(blockedModal())return;window.CWP21Game?.cancelPursuitTracking?.();tapPlanner?.cancel();tapRouteGoal=null;tapRouteMeta=null;route=[];const move=streetStepper.resolve(player,dx,dy);if(move){const foot=freeWalk.foot();if(foot){characterPainter.routeFrom(player,foot,'player',performance.now());freeWalk.clear();}characterPainter.acceptMove(player,move.position,'player',performance.now(),move.duration);player=move.position;steps++;follow=true;update();return {duration:move.duration};}blocked++;const now=performance.now();if(now-lastBlockedNotice>900){lastBlockedNotice=now;tell(!world.members.has(key([player[0]+dx,player[1]+dy]))&&!world.wet([player[0]+dx,player[1]+dy])&&!world.solid.has(key([player[0]+dx,player[1]+dy]))?'You cannot walk on that ground yet. Choose a path, courtyard or open verge.':'The wall, water or closed frontage blocks that step. Follow accessible ground.');}update();}
// Keep street progress close to the live position if the browser unloads the page.
let streetCheckpointAt=0,streetCheckpointKey='';
function checkpointStreet(now,flush=false){
 if(!ready||!window.CWP21Game||window.CWGameRestarting||blockedModal())return false;
 if(!flush&&now-streetCheckpointAt<2500)return false;
 const foot=freeWalk.foot(),visited=[...visits];
 const stamp=JSON.stringify([player,steps,foot,visited]);
 streetCheckpointAt=now;
 if(stamp===streetCheckpointKey)return false;
 try{
  const store=window.CWP21State.create(localStorage),record=store.read();
  if(record.pending||!record.state.flags.watchOathVersion||!record.state.flags.recruitName||
     steps<record.steps||!validSave({version:7,position:player,visited},world))return false;
  if(JSON.stringify([record.position,record.steps,record.cityFoot??null,record.visited])!==stamp)
   store.navigation(player,visited,steps,foot);
  streetCheckpointKey=stamp;
  return true;
 }catch{return false;}
}
function save(){stopMapTravel();try{const st=window.CWP21State.create(localStorage);st.navigation(player,[...visits],steps,freeWalk.foot());st.project();tell('P21 saved · assignment, city position and encounter reports.');}catch{tell('The patrol could not be saved; this walk is still available.');}update();}
function camera(){follow=true;cameraMode='follow';inspectedBridge=null;zoom=DEFAULT_CITY_ZOOM;update();}
let currentPlayerView=null,streetLifeReportAt=0;
let canvasSize={width:1,height:1,pixelRatio:1};
function size(){const r=canvas.getBoundingClientRect(),d=Math.min(devicePixelRatio||1,LOW_MEMORY?PHONE_SHARPNESS:2);canvasSize={width:r.width,height:r.height,pixelRatio:d};canvas.width=Math.round(r.width*d);canvas.height=Math.round(r.height*d);ctx.setTransform(d,0,0,d,0,0);follow=true;cameraMode='follow';zoom=DEFAULT_CITY_ZOOM;}
function polygon(points,fill,stroke,g=ctx){g.beginPath();points.forEach((p,i)=>i?g.lineTo(p.x,p.y):g.moveTo(p.x,p.y));g.closePath();if(fill){g.fillStyle=fill;g.fill();}if(stroke){g.strokeStyle=stroke;g.lineWidth=.7;g.stroke();}}
const diamond=p=>[[p[0]-.5,p[1]-.5],[p[0]+.5,p[1]-.5],[p[0]+.5,p[1]+.5],[p[0]-.5,p[1]+.5]].map(p=>project(p));
function visibleNear(bounds,r,margin=50){const x=(bounds[0]-cam.x)*zoom+r.width/2,y=(bounds[1]-cam.y)*zoom+r.height*.5;return x<r.width+margin&&x+bounds[2]*zoom>-margin&&y<r.height+margin&&y+bounds[3]*zoom>-margin;}
function visible(bounds,r){return visibleNear(bounds,r,50);}
function actorVisible(p,r){
 const q=project(p);
 return visible([q.x-60,(sceneBaseline?project(p):q).y-160,120,180],r);
}
function alphaAt(o,p){if(o.sampleAlpha)return o.sampleAlpha(p);if(!o.im)return p.x>o.bounds[0]&&p.x<o.bounds[0]+o.bounds[2]&&p.y>o.bounds[1]&&p.y<o.bounds[1]+o.bounds[3]?1:0;const q=project(o.p),x=Math.floor((p.x-q.x)/o.scale+o.anchor[0]),y=Math.floor((p.y-q.y)/o.scale+o.anchor[1]);return x>=0&&y>=0&&x<o.im.width&&y<o.im.height?o.alpha.sample(x,y):0;}
function inFront(p,o){if(o.bridgePart)return bridgeActorInFront(p,o);if(o.e045DepthContract){const relation=actorDepthRelation(p,o.e045DepthContract);if(relation!==null)return relation;}const r=o.rect;return p[0]>r[0]+r[2]-.5||p[1]>r[1]+r[3]-.5;}
// Image structures share the proven bridge-local window compositor; opaque art remains outside actor windows.
const frontFade=!/[?&]frontfade=0(&|$)/.test(location.search);
let bridgeCutawayMasks=new Map();
function cutaways(list,people,playerPosition=player){
 const op=new Map(list.map(o=>[o.id,1])),sets=[];
 bridgeCutawayMasks=new Map();faded=[];minimumTransmission=1;
 const palaceOccluder=o=>o.id==='PALACE-MAIN-RANGE-v2';
 const walkingScenery=o=>o.bridgePart?bridgeHouseCutawayEligible(o):cityCutawayEligible(o);
 for(const p of people){
  const isPlayer=p===playerPosition,publicApproach=fullBodyPublicApproach(p),q=project(p),samples=[];
  const h=isPlayer?window.CWCharacters.height(characterPainter.playerMeta,characterPainter.playerKey):58;
  for(const dx of [-6,0,6]){
   for(const dy of publicApproach?[-.95,-.75,-.5,-.25,-.1,0]:[-.9,-.7,-.5,-.3]){
    samples.push({x:q.x+dx,y:q.y+dy*h});
   }
  }
  const feet=[{x:q.x-6,y:q.y},{x:q.x,y:q.y},{x:q.x+6,y:q.y}];
  const groundSamples=fade&&isPlayer?walkingGroundSamples(p,{world,ground:openGround,project}):[];
  const canRevealPaving=groundSamples.length?e045PavingSweep(world,p):null;
  const groundOnly=new Set();
  const localScenery=o=>o.im&&(!o.paint||o.legacyFitted);
  const cover=list.filter(o=>{
   const [x,y,w,height]=o.bounds;
   if(preserveE046P06Foreground(o,p))return false;
   const walking=walkingScenery(o);
   const actorInBounds=q.x+6>=x&&q.x-6<=x+w&&q.y>=y&&q.y-h<=y+height;
   if(actorInBounds&&!inFront(p,o)&&(samples.some(sample=>alphaAt(o,sample)>.02)||
    ((palaceOccluder(o)||walking)&&feet.some(sample=>alphaAt(o,sample)>.02))))return true;
   if(!groundSamples.length||!walking||!localScenery(o))return false;
   const hidesPaving=groundSamples.some(({world:step,screen})=>
    screen.x>=x&&screen.x<=x+w&&screen.y>=y&&screen.y<=y+height&&
    !inFront(step,o)&&alphaAt(o,screen)>.02&&(!canRevealPaving||canRevealPaving(step)));
   if(hidesPaving)groundOnly.add(o);
   return hidesPaving;
  });
  const bridge=cover.filter(o=>localScenery(o)&&(bridgeLocalCutawayEligible(o)||cityCutawayEligible(o)));
  const structural=cover.filter(o=>!bridge.includes(o)),selected=fade?applyCityCutaways(op,structural):[];
  if(fade&&bridge.length){
   const approach=nearBridgeLanding(p,allBridges.bridges)||publicApproach;
   for(const o of bridge){
    let mask=(palaceOccluder(o)||approach&&(!o.bridgePart||bridgeHouseCutawayEligible(o)))
     ?approachRoofCutawayMask(q,h,bridge.length):bridgeLocalCutawayMask(q,h,bridge.length);
    if(o.actorFootCutaway){
     const foot=o.actorFootCutaway;
     mask.y=q.y-h*(foot.centerHeight??.4);mask.rx=foot.width??mask.rx;
     mask.ry=Math.max(30,h*(foot.heightFactor??.8));
     if(o.id.startsWith('MATE-GAP-')){
      if(Number.isFinite(foot.opacity))mask.opacity=foot.opacity;
      if(foot.toFoundation)mask.toY=Math.max(mask.y,Math.min(q.y+260,project([o.rect[0]+o.rect[2]-.5,o.rect[1]+o.rect[3]-.5]).y+12));
     }
    }
    if(walkingScenery(o))mask=walkingCutawayMask(mask,q,h,isPlayer,bridge.length,groundOnly.has(o));
    // A narrow reveal keeps even small workshop roofs recognisable while
    // leaving the officer’s body and forward foot visible on the approach.
    const limit=o.actorFootCutaway?.walkingLimit;
    if(limit)mask={...mask,rx:Math.min(mask.rx,limit.rx),ry:Math.min(mask.ry,limit.ry),opacity:Math.max(mask.opacity,limit.opacityFloor),groundOnly:true};
    // The joined west frontage is thin on screen at this angle. Keep its
    // outer roof and wall opaque while the player crosses the public seam.
    if(isPlayer&&o.id==='E045-WEST-COMPOSITION-P01'&&p[2]==='E045'){
     const edgeDistance=Math.min(p[0]-36,38.5-p[0],p[1]-213,215-p[1]);
     if(edgeDistance>0){
      const t=Math.min(1,edgeDistance/.5),weight=t*t*(3-2*t);
      mask={...mask,rx:mask.rx+(Math.min(mask.rx,34)-mask.rx)*weight};
     }
    }
    const masks=bridgeCutawayMasks.get(o.id)||[];
    masks.push(mask);bridgeCutawayMasks.set(o.id,masks);
   }
   selected.push(...bridge);
  }
  sets.push({samples,cover:selected.filter(o=>!groundOnly.has(o))});
 }
 if(fade&&mate481S007)for(const p of people)applyS007GroundReveal({world,ground:openGround,footProbes:footProbeOffsets,player:p,objects:list,project,alphaAt,masks:bridgeCutawayMasks,height:window.CWCharacters.height(characterPainter.playerMeta,characterPainter.playerKey)});
 if(fade&&mate481S008)for(const p of people)applyS008GroundReveal({world,ground:openGround,footProbes:footProbeOffsets,player:p,objects:list,project,alphaAt,masks:bridgeCutawayMasks,height:window.CWCharacters.height(characterPainter.playerMeta,characterPainter.playerKey)});
 if(fade&&mate481S009)for(const p of people)applyS009GroundReveal({world,ground:openGround,footProbes:footProbeOffsets,player:p,objects:list,project,alphaAt,masks:bridgeCutawayMasks,height:window.CWCharacters.height(characterPainter.playerMeta,characterPainter.playerKey)});
 if(fade&&mate481S015)for(const p of people)applyS015GroundReveal({world,ground:openGround,footProbes:footProbeOffsets,player:p,objects:list,project,alphaAt,masks:bridgeCutawayMasks,height:window.CWCharacters.height(characterPainter.playerMeta,characterPainter.playerKey)});
 if(fade&&mate481S016)for(const p of people)applyS016GroundReveal({world,ground:openGround,footProbes:footProbeOffsets,player:p,objects:list,project,alphaAt,masks:bridgeCutawayMasks,height:window.CWCharacters.height(characterPainter.playerMeta,characterPainter.playerKey)});
 if(fade&&mate481S017)for(const p of people)applyS017GroundReveal({world,ground:openGround,footProbes:footProbeOffsets,player:p,objects:list,project,alphaAt,masks:bridgeCutawayMasks,height:window.CWCharacters.height(characterPainter.playerMeta,characterPainter.playerKey)});
 if(fade&&mate481S020)for(const p of people)applyS020GroundReveal({world,ground:openGround,footProbes:footProbeOffsets,player:p,objects:list,project,alphaAt,masks:bridgeCutawayMasks,height:window.CWCharacters.height(characterPainter.playerMeta,characterPainter.playerKey)});
 if(fade)for(const p of people)e031ReturnedDoorReveal({world,ground:openGround,footProbes:footProbeOffsets,player:p,objects:list,project,alphaAt,masks:bridgeCutawayMasks,height:window.CWCharacters.height(characterPainter.playerMeta,characterPainter.playerKey)});
 if(fade&&mate481S006)for(const p of people)applyS006GroundReveal({world,ground:openGround,footProbes:footProbeOffsets,player:p,objects:list,project,alphaAt,masks:bridgeCutawayMasks,height:window.CWCharacters.height(characterPainter.playerMeta,characterPainter.playerKey)});
 if(fade&&mate481S005)for(const p of people)applyS005GroundReveal({world,ground:openGround,footProbes:footProbeOffsets,player:p,objects:list,project,alphaAt,masks:bridgeCutawayMasks,height:window.CWCharacters.height(characterPainter.playerMeta,characterPainter.playerKey)});
 if(fade&&mate481S004)for(const p of people)applyS004GroundReveal({world,ground:openGround,footProbes:footProbeOffsets,player:p,objects:list,project,alphaAt,masks:bridgeCutawayMasks,height:window.CWCharacters.height(characterPainter.playerMeta,characterPainter.playerKey)});
 if(fade&&mate481S003)for(const p of people)applyS003GroundReveal({world,ground:openGround,footProbes:footProbeOffsets,player:p,objects:list,project,alphaAt,masks:bridgeCutawayMasks,height:window.CWCharacters.height(characterPainter.playerMeta,characterPainter.playerKey)});
 if(fade&&mate481S002)for(const p of people)applyS002GroundReveal({world,ground:openGround,footProbes:footProbeOffsets,player:p,objects:list,project,alphaAt,masks:bridgeCutawayMasks,height:window.CWCharacters.height(characterPainter.playerMeta,characterPainter.playerKey)});
 if(fade)applyPalaceApproachGround({palaceRect:palaceB&&universityStreets?palaceB.rect:null,world,ground:openGround,footProbes:footProbeOffsets,people,objects:list,project,alphaAt,masks:bridgeCutawayMasks,height:window.CWCharacters.height(characterPainter.playerMeta,characterPainter.playerKey)});
 if(fade)for(const p of people)applyE045GroundReveal({world,ground:openGround,footProbes:footProbeOffsets,player:p,objects:list,project,alphaAt,masks:bridgeCutawayMasks,height:window.CWCharacters.height(characterPainter.playerMeta,characterPainter.playerKey)});
 if(fade&&e045Riverfront)for(const p of people)e045Riverfront.revealGround({world,ground:openGround,footProbes:footProbeOffsets,player:p,objects:list,alphaAt,masks:bridgeCutawayMasks,height:window.CWCharacters.height(characterPainter.playerMeta,characterPainter.playerKey)});
 if(fade)for(const p of people)applyE045PairGroundReveal({receiver:e045Pair,world,ground:openGround,footProbes:footProbeOffsets,player:p,objects:list,project,alphaAt,masks:bridgeCutawayMasks,height:window.CWCharacters.height(characterPainter.playerMeta,characterPainter.playerKey)});
 if(fade)revealE045WestDoor({receiver:e045West,state:e045WestState,player:playerPosition,objects:list,project,alphaAt,masks:bridgeCutawayMasks});
 if(fade&&treacleFrontage)revealTreacleFootway({player:playerPosition,world,ground:openGround,objects:list,project,alphaAt,masks:bridgeCutawayMasks,join:neighbourhoodStreets?.treacleJoin});
 if(fade&&n568Contact.canUse(playerPosition))applyN568DoorReveal({receiver:n568Receiver,player:playerPosition,objects:list,project,alphaAt,inFront,masks:bridgeCutawayMasks});
 // Testers 26 Nov: on a phone, rooftops nearer the camera hid the street around the officer.
 // Buildings in front of the player and close to them on screen turn see-through. ?frontfade=0 turns it off.
 if(fade&&frontFade&&playerPosition){const q=project(playerPosition),rx=150,top=q.y-70,bottom=q.y+130;
  for(const o of list){if(!cityCutawayEligible(o)||o.bridgePart)continue;const [x,y,w,height]=o.bounds;
   if(x>q.x+rx||x+w<q.x-rx||y>bottom||y+height<top||y+height<q.y+8)continue;
   if(inFront(playerPosition,o))continue;
   // Only the buildings right by the officer: a far block that merely overlaps on a zoomed-out screen stays solid.
   const r=o.rect;if(r){const dx=Math.max(r[0]-.5-playerPosition[0],0,playerPosition[0]-(r[0]+r[2]-.5)),dy=Math.max(r[1]-.5-playerPosition[1],0,playerPosition[1]-(r[1]+r[3]-.5));if(Math.hypot(dx,dy)>3.5)continue;}
   op.set(o.id,Math.min(op.get(o.id)??1,.42));}}
 for(const {samples,cover} of sets)for(const p of samples){let tr=1;for(const o of cover){const local=bridgeCutawayMasks.get(o.id)?.filter(mask=>localCutawayContains(mask,p));const opacity=local?.length?Math.min(...local.map(mask=>mask.opacity)):op.get(o.id);tr*=1-opacity*alphaAt(o,p);}minimumTransmission=Math.min(minimumTransmission,tr);}faded=[...new Set([...op].filter(([,a])=>a<1).map(([id])=>id).concat([...bridgeCutawayMasks.keys()]))];const transmission=minimumTransmission.toFixed(5),fadedIDs=faded.join(',');if(canvas.dataset.transmission!==transmission)canvas.dataset.transmission=transmission;if(canvas.dataset.faded!==fadedIDs)canvas.dataset.faded=fadedIDs;return op;}
let sceneCtx=null;// Scenery draws here; city-scene-tiles.mjs points it at a tile while painting one.
function drawImageObject(o,opacity){const p=project(o.p);drawLocalCutaway(sceneCtx||ctx,o.im,[p.x-o.anchor[0]*o.scale,p.y-o.anchor[1]*o.scale,o.im.width*o.scale,o.im.height*o.scale],bridgeCutawayMasks.get(o.id),opacity);}
function drawLitScenery(o,opacity){
 const ctx=sceneCtx||canvasCtx;
 const masks=bridgeCutawayMasks.get(o.id);
 if(o.cutawayLayers&&masks?.length){
  for(const layer of o.cutawayLayers){
   const local=layer.cutawayRadius?masks.map(m=>({...m,rx:m.walking?m.rx:Math.min(m.rx,layer.cutawayRadius),toY:Math.max(m.toY||m.y,Math.min(m.y+260,layer.cutawayFoundationY+12))})):masks;
   const paint=()=>drawLocalCutaway(ctx,layer.im,layer.bounds,local,opacity);
   windowLighting.drawScenery(ctx,layer,opacity,paint,(g,image,box,alpha)=>drawLocalCutaway(g,image,box,local,alpha));
  }
  return;
 }
 if(o.roofHidden&&masks?.length){
  const full=windowLighting.stableScenery(o);
  const hidden=full&&windowLighting.stableScenery(o.roofHidden);
  if(full&&hidden){
   drawLocalCutaway(ctx,full.image,full.box,masks,opacity,(o.actorFootCutaway?.groundOnly||masks.some(m=>m.groundOnly))?undefined:g=>g.drawImage(hidden.image,...hidden.box));
   return;
  }
 }
 windowLighting.drawScenery(ctx,o,opacity,()=>drawObject(o,opacity),masks?(g,image,box,alpha)=>drawLocalCutaway(g,image,box,masks,alpha):undefined);
}
function drawObject(o,opacity){const ctx=sceneCtx||canvasCtx;ctx.save();if(o.paint){drawLocalCutaway(ctx,o.paint,o.bounds,bridgeCutawayMasks.get(o.id),opacity);}else if(o.im){drawImageObject(o,opacity);}else{ctx.globalAlpha=opacity;const g=o.points,t=o.top;polygon([g[0],g[1],t[1],t[0]],'#7e7965','#403e32',ctx);polygon([g[1],g[2],t[2],t[1]],'#555747','#363c34',ctx);polygon(t,o.color,'#3f4335',ctx);ctx.strokeStyle='#ffffff16';ctx.lineWidth=1;for(let i=1;i<4;i++){const f=i/4;ctx.beginPath();ctx.moveTo(t[0].x+(t[3].x-t[0].x)*f,t[0].y+(t[3].y-t[0].y)*f);ctx.lineTo(t[1].x+(t[2].x-t[1].x)*f,t[1].y+(t[2].y-t[1].y)*f);ctx.stroke();}}ctx.restore();}
function person(p,id,now,g=ctx){if(id==='dibbler'){window.CWP21Game?.dibbler?.draw(g,p,project);return;}characterPainter.draw(g,p,id==='watch-recruit'?'player':id,project,now);window.CWP21Game?.newspaperSellers?.drawPaper(g,p,id,project);}
let groundErrorReported=false,sceneryErrorReported=false;
const ground=new GroundPainter({...cobbles,quay_art_files:[]},{baseURL:'assets/city-v011/cobbles/',maxDecoded:24,concurrency:2,onError:()=>{if(!groundErrorReported){groundErrorReported=true;tell('Some street paintings could not load. The patrol is available; the paintings will retry.');}}});
// Old University ground remains in source history; Mark approved its replacement
// by the shared cobble/flagstone finish. Bespoke court scenery is retained.
let conceptGround=null;
let shadesGround=null;
if(shadesStreets?.report().enabled)try{const m=await read('assets/shades-streets-v1/ground.json?v=p21-b407-s039-reuse');shadesGround=new GroundPainter(m,{baseURL:'assets/shades-streets-v1/',maxDecoded:12,concurrency:1});}catch(e){console.warn('Shades paving unavailable; retaining existing ground',e);}
addEventListener('pagehide',e=>{if(!e.persisted)conceptGround?.dispose();});
addEventListener('pagehide',e=>{if(!e.persisted)shadesGround?.dispose();});
addEventListener('pagehide',e=>{if(!e.persisted){ground.dispose();riverPainter.dispose();bridgePainter.dispose();bankPainter.dispose();}});
const wornTile=createWornTile(images.get('assets/paving-coverage-v1/courtyard-ground-v1.webp'),{release:im=>{images.delete('assets/paving-coverage-v1/courtyard-ground-v1.webp');releaseConstructionSource('assets/paving-coverage-v1/courtyard-ground-v1.webp',im);}});
const quarterObjects=objects.filter(o=>o.quarter&&!watchNeighbourhood?.replaces(o.id)&&!watchFrontageExtension?.replaces(o.id)&&!watchIndividualHouses?.replaces(o.id)&&!watchFourthHouses?.replaces(o.id)&&!watchCourtyardHouses?.replaces(o.id)&&!watchRemainingHouses?.replaces(o.id));
const sceneryObjects=[...roofObjects.filter(o=>!e025Receiver?.replaces(o.rect)&&!sectionS041Reuse?.replaces(o.rect)&&!sectionS036Reuse?.replaces(o.rect)&&!sectionS052Reuse?.replaces(o.rect)&&!sectionS048Reuse?.replaces(o.rect)&&!sectionS039Reuse?.replaces(o.rect)&&!sectionS042Reuse?.replaces(o.rect)&&!sectionS040Reuse?.replaces(o.rect)&&!sectionS043Reuse?.replaces(o.rect)&&!sectionS037Reuse?.replaces(o.rect)&&!sectionS035Reuse?.replaces(o.rect)&&!sectionS030S031Reuse?.replaces(o.rect)&&!sectionParkLane?.replaces(o.rect)&&!sectionCunning?.replaces(o.rect)&&!sectionS055Reuse?.replaces(o.rect)&&!sectionS057Reuse?.replaces(o.rect)&&!sectionS054Reuse?.replaces(o.rect)&&!sectionS059Reuse?.replaces(o.rect)&&!sectionS061Reuse?.replaces(o.rect)&&!mate481S007?.replaces(o.rect)&&!mate481S008?.replaces(o.rect)&&!mate481S009?.replaces(o.rect)&&!mate481S015?.replaces(o.rect)&&!mate481S016?.replaces(o.rect)&&!mate481S017?.replaces(o.rect)&&!mate481S020?.replaces(o.rect)&&!mate481S021?.replaces(o.rect)&&!mate481S022?.replaces(o.rect)&&!sectionS013?.replaces(o.rect)&&!sectionS014?.replaces(o.rect)&&!sectionS025?.replaces(o.rect)&&!sectionS044?.replaces(o.rect)&&!sectionS028?.replaces(o.rect)&&!sectionS032?.replaces(o.rect)&&!sectionS038?.replaces(o.rect)&&!sectionS045?.replaces(o.rect)&&!mate481S006?.replaces(o.rect)&&!mate481S005?.replaces(o.rect)&&!mate481S004?.replaces(o.rect)&&!mate481S002?.replaces(o.rect)&&!mate481S003?.replaces(o.rect)&&!sectionS011?.replaces(o.rect)&&!sectionS010?.replaces(o.rect)&&!sectionS012?.replaces(o.rect)&&!docksideBuildings?.replaces(o.id)&&!docksideExtension?.replaces(o.id)&&!docksideHouses?.replaces(o.rect)&&!ankhNorthHouses?.replaces(o.rect)&&!parcel570?.replaces(o.rect)&&!parcel569?.replaces(o.rect)&&!parcel568?.replaces(o.rect)&&!parcel613?.replaces(o.rect)&&!parcel591?.replaces(o.rect)&&!parcel583?.replaces(o.rect)&&!parcel582?.replaces(o.rect)&&!parcel562?.replaces(o.rect)&&!parcel590?.replaces(o.rect)&&!palacePrecinct.replacesRoof(o.rect)&&!guildReplaces(o.rect)&&!universityStreets?.replaces(o.rect)&&!shadesStreets?.replacesObject(o)&&!dimwellWorkshop?.replaces(o.rect)&&!e043Premise?.replaces(o.rect)&&!e043Premise002?.replaces(o.rect)&&!e043Premise003?.replaces(o.rect)&&!e043Premise004?.replaces(o.rect)&&!e045Premise?.replaces(o.rect)&&!e045Premise002?.replaces(o.rect)&&!wharfingerStreets?.replaces(o.rect)&&!wharfingerExtension?.replaces(o.rect)&&!wharfingerEast?.replaces(o.rect)&&!wharfingerWest?.replaces(o.rect)&&!wharfingerRear?.replaces(o.rect)&&!wharfingerRange?.replaces(o.rect)).map(o=>fitLegacyBuilding({id:o.id,im:o.im,meta:houseMeta.find(m=>'legacy:'+m.id===o.sourceAsset),rect:o.rect,alpha:o.alpha,fallback:o})),...objects.filter(o=>!docksideBuildings?.replaces(o.id)&&!docksideExtension?.replaces(o.id)&&!palacePrecinct.replaces(o.id)&&!shadesStreets?.replacesLandmark(o.landmark?.game_id)&&!(smallGods&&o.id==='landmark:temple')&&!watchNeighbourhood?.replaces(o.id)&&!watchFrontageExtension?.replaces(o.id)&&!watchIndividualHouses?.replaces(o.id)&&!watchFourthHouses?.replaces(o.id)&&!watchCourtyardHouses?.replaces(o.id)&&!watchRemainingHouses?.replaces(o.id))];


window.CWPhoneBoot?.stage('Preparing street surfaces');
const reservedCollisionModes=['explicit-e045-reservation','explicit-e046-p04-p05-reservation','explicit-e046-p06-reservation','explicit-hide-park-reservation','explicit-hide-park-north-reservation','explicit-park-prop'];
let mateStreetArt={rects:[],recoveryRects:[],drawGround(){},report:()=>({ready:false,originalSceneRetained:true})};
try{mateStreetArt=await createGapFrontages({objects:sceneryObjects,world,read,load,pixels,lightAnchors:watchLightAnchors});}catch(error){console.warn('Street frontage candidate unavailable; existing streets retained',error);}
// Retire the verified generic filler plots while preserving named landmarks
// and fallback roofs outside this approved removal set.
const retiredLegacyFillerIds=new Set(["roof:126","roof:250","roof:251","roof:252","roof:260","roof:261","roof:262","roof:263","roof:275","roof:276","roof:277","roof:278","roof:283","roof:285","roof:291","roof:292","roof:293","roof:294","roof:302","roof:303","roof:305","roof:306","roof:308","roof:309","roof:318","roof:325","roof:326","roof:327","roof:328","roof:337","roof:338","roof:340","roof:353","roof:375","roof:386","roof:388","roof:395","roof:396","roof:397","roof:398","roof:400","roof:412","roof:418","roof:419","roof:420","roof:421","roof:431","roof:437","roof:438","roof:439","roof:440","roof:454","roof:455","roof:456","roof:471","roof:472","roof:473","roof:474","roof:485","roof:486","roof:487","roof:488","roof:490","roof:491","roof:492","roof:493","roof:502","roof:503","roof:504","roof:505","roof:506","roof:508","roof:509","roof:510","roof:511","roof:523","roof:524","roof:525","roof:526","roof:528","roof:529","roof:530","roof:531","roof:532","roof:533","roof:546","roof:547","roof:548","roof:549","roof:551","roof:552","roof:553","roof:554","roof:555","roof:556","roof:557","roof:575","roof:576","roof:577","roof:578","roof:580","roof:581","roof:582","roof:583","roof:584","roof:585","roof:586","roof:609","roof:61","roof:610","roof:611","roof:612","roof:614","roof:615","roof:616","roof:617","roof:618","roof:619","roof:620","roof:621","roof:622","roof:623","roof:65","roof:95"]);
const retiredLegacyFootprints=[];
for(let i=sceneryObjects.length-1;i>=0;i--){
 const o=sceneryObjects[i];
 if(retiredLegacyFillerIds.has(o.id)&&o.sourceAsset?.startsWith('legacy:')){
  retiredLegacyFootprints.push(o.rect);
  sceneryObjects.splice(i,1);
 }
}
const e045SharedCourtIDs=new Set(['parcel613:dwelling','parcel590:dwelling','parcel591:dwelling','parcel568:dwelling','parcel569:dwelling','parcel570:dwelling','E045-N568-ORIGINAL','E045-S569-WEST']);
const e045SharedCourtFootprints=sceneryObjects.filter(o=>e045SharedCourtIDs.has(o.id)&&o.rect).map(o=>o.rect);
const pavingUnderlay=createPavingUnderlay(world,infill.privateCourts,{...CITY_LAND_FINISH,landLabel:'Painted earth and broken flags beneath retained street paving; active-building foundation contacts',cobbles:images.get('assets/paving-coverage-v1/cobbles.webp'),flags:images.get('assets/paving-coverage-v1/flags.webp'),worn:wornTile,decals:[['dark_muddy_street_patch',[89,114],.32],['moss_cracked_cobblestones',[117,155],.27],['small_dirty_puddle',[50,64],.4]].map(([name,anchor,scale])=>({image:images.get('assets/graphics-p17/shades/sprites/streets/'+name+'.exact.webp'),anchor,scale}))},{grid:data.grid,sharedCourtFootprints:e045SharedCourtFootprints,footprints:sceneryObjects.filter(o=>o.rect&&!reservedCollisionModes.includes(o.collisionMode)).map(o=>o.rect)});
const cityFootways=createCityFootways(world,Object.fromEntries(await Promise.all(['cobbles-a','cobbles-b','flags-a','flags-b'].map(async name=>[name,await load('assets/city-paving-v2/'+name+'.webp')]))),{grid:data.grid,surfaceVersion:()=>ready?0:null,boundClipIntersections:LOW_MEMORY,sharedCourtFootprints:e045SharedCourtFootprints,legalPoint:p=>openGround.clearPoint(p),footprints:sceneryObjects.filter(o=>o.rect&&!reservedCollisionModes.includes(o.collisionMode)&&!o.bridgePart).map(o=>o.rect)});
let paintedShoplane=null;
try{paintedShoplane=await createShoplaneGround({read,load});}catch(e){console.warn('Fitted shop-lane paving unavailable; retained ground remains visible',e);}
window.CWPhoneBoot?.stage('Checking accessible ground');
// Public frontage corrections; the held routes themselves stay excluded.
const streetEdgeRepairs=[
 {ownerEdgeID:'E011',relationIDs:['E076'],polygon:[[129,159],[130,159],[130,160],[129,160]],sameStreetOnly:true}, // Lower Broad Way
 {ownerEdgeID:'E035',relationIDs:['E074'],polygon:[[80,244],[82,244],[82,246],[80,246]],sameStreetOnly:true}, // Shades access
 {ownerEdgeID:'E062',relationIDs:['E069'],polygon:[[131.5,252],[132.5,252],[132.5,253],[131.5,253]],sameStreetOnly:true}, // Guild offices
];
// The refitted rear store leaves one verified row of public paving between
// the Palace approach and University approach. Keep Palace-side ownership
// through the dry-ground flood so earlier route/save states stay valid.
const palaceRearStore=sceneryObjects.find(o=>o.id==='uu18:060:rear_store');
const palacePassageAnchors=palaceB&&universityStreets&&palaceRearStore?.rect.join(',')==='159.5,213.26,2,6'
 ? [159,160,161].map(x=>({position:[x,212],edgeID:'E010'})): [];
// Navigation covers the wall and its 16-cell surround even when decorative art is unavailable.
const wallLayout=await read('assets/city-walls296/layout.json?v=p21-b407-s039-reuse');
const [wallWest,wallNorth,wallEast,wallSouth]=wallLayout.envelope.bounds;
const patrolBounds=[Math.floor(wallWest-16),Math.floor(wallNorth-16),Math.ceil(wallEast+16),Math.ceil(wallSouth+16)];
const openGround=openPublicGround(world,sceneryObjects.filter(o=>!o.countryside&&!reservedCollisionModes.includes(o.collisionMode)),data,{reach:Infinity,bounds:patrolBounds,retiredFootprints:retiredLegacyFootprints,publicServiceCrossings:[...streetEdgeRepairs,{"ownerEdgeID":"E028","relationIDs":["E077"],"polygon":[[175,237],[180,237],[180,241],[175,241]]},{"ownerEdgeID":"E043","relationIDs":["E082"],"polygon":[[40,96],[48,96],[48,110],[40,110]]},{"ownerEdgeID":"E042","relationIDs":["E073","E075"],"polygon":[[74,59],[84,59],[84,70],[74,70]]},{"ownerEdgeID":"E052","relationIDs":["E079"],"polygon":[[114,255],[117,255],[117,258],[114,258]]},{"ownerEdgeID":"E035","relationIDs":["E074"],"polygon":[[79,245.5],[82,245.5],[82,246.5],[79,246.5]]},{"ownerEdgeID":"E035","relationIDs":["E074"],"polygon":[[80.5,244.5],[82.5,244.5],[82.5,245.5],[80.5,245.5]]},{"ownerEdgeID":"E046","relationIDs":["E070"],"polygon":[[40,245],[42,245],[42,248],[40,248]]}],privateAreas:[...infill.privateCourts.map(c=>c.rect),...(edgeFill?.privateAreas||[])],retainClearAnchors:[...palacePassageAnchors,...e045ContactAnchorRequests(sceneryObjects),...e045WorkroomAnchorRequests(sceneryObjects)]});
let e045WorkshopState=null;try{if(e045Workshop)e045WorkshopState=activateE045Workshop({world,ground:openGround,receiver:e045Workshop,originalMembers:streetLifeHomeMembers});}catch(error){e045Workshop.discard(sceneryObjects);e045Workshop=null;console.error('E045 workshop reservation rejected; current ground retained',error);}
let e045PairState=null,e045PairGround=null;try{if(e045Pair){e045PairState=activateE045Pair({world,ground:openGround,receiver:e045Pair,originalMembers:streetLifeHomeMembers,createSurface:()=>createE045PairGround({contract:e045Pair.data.ground,world,clearPoint:openGround.clearPoint,texture:images.get('assets/city-paving-v2/cobbles-b.webp'),createCanvas:(w,h)=>{const c=document.createElement('canvas');c.width=w;c.height=h;return c;}})});e045PairGround=e045PairState.surface;}}catch(error){e045Pair.discard(sceneryObjects);e045Pair=null;console.error('E045 pair reservation rejected; current scene retained',error);}
let e045WestState=null;try{if(e045West){e045WestState=activateE045West({world,ground:openGround,receiver:e045West,originalMembers:streetLifeHomeMembers,store:window.CWP21State.create(localStorage),Chase:window.CWChase});if(e045WestState.recovery)savedNavigation=e045WestState.recovery.record;}}catch(error){e045West?.discard(sceneryObjects);e045West=null;console.warn('E045 west reservation rejected; current scene retained',error);}
canvas.dataset.e045West=JSON.stringify(e045WestState?.report()||{ready:false,originalSceneRetained:true});
let e046P03State=null;try{if(e046P03)e046P03State=activateE046P03({world,ground:openGround,receiver:e046P03,originalMembers:streetLifeHomeMembers,streetPath});}catch(error){e046P03.discard(sceneryObjects);e046P03=null;console.error('E046 P03 reservation rejected; current scene retained',error);}
canvas.dataset.e046P03=JSON.stringify(e046P03State?.report()||{ready:false,originalSceneRetained:true});
let e046P04P05State=null;try{if(e046P04P05){e046P04P05State=activateE046P04P05({world,ground:openGround,receiver:e046P04P05,originalMembers:streetLifeHomeMembers,streetPath});e046P04P05.retireLegacy(sceneryObjects);}}catch(error){e046P04P05?.discard(sceneryObjects);e046P04P05=null;console.error('E046 P04/P05 activation rejected; roofs 563/564 retained',error);}
window.CWE046P04P05State=e046P04P05State;
canvas.dataset.e046P04P05=JSON.stringify(e046P04P05State?.report()||{ready:false,legacyRetired:false});
let e046P06State=null;try{if(e046P06){e046P06State=activateE046P06({receiver:e046P06,world,ground:openGround,originalMembers:streetLifeHomeMembers});e046P06.retireLegacy(sceneryObjects);}}catch(error){e046P06?.discard(sceneryObjects);e046P06=null;console.error('E046 P06 activation rejected; parcel663/roof566 retained',error);}
let treacleFrontage=null;
try{treacleFrontage=stageTreacleFrontage({world,ground:openGround,objects:sceneryObjects,addSprites:rows=>rows.map(args=>makeSprite(...cityImageDensity.sprite(args))),lightAnchors:watchLightAnchors,texture:await load('assets/treacle-turnout/materials.webp'),store:window.CWP21State.create(localStorage),Chase:window.CWChase});if(treacleFrontage.recovery)savedNavigation=treacleFrontage.recovery;}
catch(error){console.warn('Treacle frontage held',error);}
window.CWE046P06State=e046P06State;
canvas.dataset.e046P06=JSON.stringify(e046P06State?.report()||{ready:false,legacyRetired:false});
const hideParkState=activateHideParkPremises({receiver:hideParkPremises,world,ground:openGround,originalMembers:streetLifeHomeMembers});
const hideParkRecovery=hideParkState?.persistRecovery(window.CWP21State.create(localStorage),window.CWChase);
if(hideParkRecovery)savedNavigation=hideParkRecovery.record;
canvas.dataset.hideParkPremises=JSON.stringify(hideParkState?.report()||{ready:false,newBuildings:0});
// The large Mended Drum (23 Nov 2026) retires the street cells under its 9 x 8 plot.
const drumRow=landmarkExteriors.manifest.instances.find(r=>r.landmarkID==='drum'),drumDoor=world.doors.get('drum');
const drumPlot=drumRow&&drumDoor&&drumRow.rect[2]*drumRow.rect[3]>30?activateDrumPlot({world,ground:openGround,rect:drumRow.rect,door:drumDoor.position,reachable:()=>streetPath(world,[126,132,'RC1'],drumDoor.position.slice(0,2),drumDoor.edge)!==null}):null;
canvas.dataset.drumPlot=JSON.stringify(drumPlot?.report()||{active:false});
// Mark 26 Nov 2026: stay inside the city. Everything beyond the wall's outer face is fields to look at,
// not to walk; the gates are the visible end of the street. ?outside=1 restores the old open ground.
const outsideClosed=/[?&]outside=1(&|$)/.test(location.search)?[]:[[-80,-80,420,84],[-80,343,420,100],[-80,4,87,339],[242,4,100,339]].map(rect=>activateDrumPlot({world,ground:openGround,rect,door:[126,132],reachable:()=>true}));
const squareMarketState=activateSquareMarket({market:squareMarket,world,ground:openGround,activatePlot:activateDrumPlot,streetPath});canvas.dataset.squareMarket=JSON.stringify(squareMarketState);
if(drumPlot&&!drumPlot.active)console.warn('Mended Drum plot held: the street is unchanged');
try{if(newBuildings)addStreetDoors(world,newBuildings.manifest);}catch(error){console.error('Street building doors unavailable',error);}
const startupCache=await startupCachePromise;
let hideParkNorthState=null;try{hideParkNorthState=activateHideParkNorth({receiver:hideParkNorth,world,ground:openGround,originalMembers:streetLifeHomeMembers,store:window.CWP21State.create(localStorage),Chase:window.CWChase,doorCheck:{...startupCheck(startupCache,'hide-park-north-doors'),fingerprint:()=>worldFingerprint(world,sceneryObjects)}});}catch(error){hideParkNorth?.discard(sceneryObjects);hideParkNorth=null;console.error('Hide Park north reservation rejected; current public ground retained',error);}
const hideParkNorthRecovery=hideParkNorthState?.persistRecovery();if(hideParkNorthRecovery)savedNavigation=hideParkNorthRecovery.record;
canvas.dataset.hideParkNorth=JSON.stringify(hideParkNorthState?.report()||{ready:false,newBuildings:0});
const parkPropsState=activateParkProps({receiver:hideParkArt,world,ground:openGround,originalMembers:streetLifeHomeMembers});
const parkRecovery=recoverHidePark({world,ground:openGround,store:window.CWP21State.create(localStorage),Chase:window.CWChase,polygon:parkRegistration.parkPolygon,relocated:[...hideParkState.rects.map(r=>[r[0],r[1],r[2]-r[0],r[3]-r[1]]),...hideParkNorthState.rects.map(r=>[r[0],r[1],r[2]-r[0],r[3]-r[1]])]});
if(parkRecovery)savedNavigation=parkRecovery.record;
canvas.dataset.hidePark=JSON.stringify(hideParkArt.report());
let postOffice=null;
try{
 postOffice=await installPostOffice({world,ground:openGround,originalMembers:streetLifeHomeMembers,objects:sceneryObjects,read,load,makeSprite,lightAnchors:watchLightAnchors});
 const recovery=recoverHidePark({world,ground:openGround,store:window.CWP21State.create(localStorage),Chase:window.CWChase,polygon:[],relocated:[postOffice.rect]});
 if(recovery)savedNavigation=recovery.record;
}catch(error){console.warn('Post Office frontage unavailable',error);}
canvas.dataset.postOffice=postOffice?JSON.stringify({door:postOffice.door.position,removed:postOffice.removed}):'unavailable';
let royalBankMint=null;
try{
 royalBankMint=await installRoyalBankAndMint({world,ground:openGround,originalMembers:streetLifeHomeMembers,objects:sceneryObjects,read,load,makeSprite});
 const recovery=recoverHidePark({world,ground:openGround,store:window.CWP21State.create(localStorage),Chase:window.CWChase,polygon:[],relocated:royalBankMint.rects});
 if(recovery)savedNavigation=recovery.record;
}catch(error){console.warn('Bank and Mint frontage unavailable',error);}
canvas.dataset.royalBank=royalBankMint?'ready':'unavailable';
let atlasStreetPlan=null,atlasStreetSurface=null;
startupMark('atlas-start');
window.CWPhoneBoot?.stage('Fitting neighbourhood streets');
// Side-street paving and the Atlas map's extra waypoints are a read-only visual layer (no
// walls, doors or routes). They are compiled after the city is ready, in the same small
// slices, so the player can move about 11 s sooner on a mid-range phone. Compiling after
// startup gives the same plan. The ground cache refreshes when each layer arrives.
let atlasStreetJob=null;const deferredGround={revision:0,errors:new Set(),pump(){}};
// Yield background painting to input and animation on phones.
const surfaceWork={
 budgetMS:LOW_MEMORY?2:6,
 pause:()=>new Promise(resolve=>{
  if(LOW_MEMORY && typeof requestIdleCallback==='function')requestIdleCallback(resolve,{timeout:100});
  else requestAnimationFrame(resolve);
 })
};
function startRiverDetail(){if(riverDetailJob)return riverDetailJob;riverDetailJob=(async()=>{if(!riverAppearance)return;let plan;try{plan=await createRiverDetailPlanSliced(riverContract,surfaceWork);}catch(error){console.warn('River detail sliced plan failed; computing it at once.',error);}riverPainter.setAppearance(riverAppearance,plan);deferredGround.revision++;})();return riverDetailJob;}
function startAtlasStreets(){if(atlasStreetJob)return atlasStreetJob;atlasStreetJob=(async()=>{try{const plan=await compileAtlasStreetsForStartup({world,ground:openGround,objects:sceneryObjects,layout:await read('assets/atlas-streets-v1/layout.json?v=p21-b407-s039-reuse')},surfaceWork);atlasStreetSurface=createAtlasStreetSurface({plan,images:Object.fromEntries(['cobbles-a','flags-b'].map(n=>[n,images.get('assets/city-paving-v2/'+n+'.webp')]))});atlasStreetPlan=plan;deferredGround.revision++;addAtlasWaypoints(plan.waypoints||[]);canvas.dataset.atlasStreets=JSON.stringify(atlasStreetSurface.report());canvas.dataset.housingLanes=JSON.stringify(atlasStreetSurface.report());}catch(error){console.warn('Atlas side-street paving unavailable; existing streets retained',error);}})();return atlasStreetJob;}
canvas.dataset.atlasStreets=JSON.stringify(atlasStreetSurface?.report()||{ready:false,originalGroundRetained:true});
// Keep old patrol/battle records when a corrected quay foundation occupies
// formerly admitted empty ground. Only positions touched by this receiver move.
startupMark('post-atlas-start');
window.CWPhoneBoot?.stage('Finishing public streets');
const e043QuayRecovery=e043Premise004?recoverHidePark({world,ground:openGround,store:window.CWP21State.create(localStorage),Chase:window.CWChase,polygon:[],relocated:[e043Premise004.report().rect]}):null;
if(e043QuayRecovery)savedNavigation=e043QuayRecovery.record;
const n568Contact=n568Receiver.activateContact({world,clearPoint:openGround.clearPoint,streetPath,footProbes:footProbeOffsets});
const s569Contact=s569Receiver.activateContact({world,clearPoint:openGround.clearPoint,streetPath,footProbes:footProbeOffsets});
const e045SectionRecovery=recoverHidePark({world,ground:openGround,store:window.CWP21State.create(localStorage),Chase:window.CWChase,polygon:[[34,195],[69,195],[69,225],[34,225]],relocated:[[42.27899999999999,198.228,3.886,4.044],[42.279,197.106,3.886,4.044],[47.881,198.987,2.744,3.304],[46.165,197.846,2.744,3.304],[54.05799999999999,199.202,2.66,3.353],[48.909,197.797,2.66,3.353],[54.519,203.779,3.761,4.566],[44,204,3.761,4.566],[53.789999999999985,211.265,3.737,4.496],[47.761,203.15,3.737,4.496],[46.547,204.965,4.273,2.873],[51.498,204,4.273,2.873],[56.571,204.6,1.509,3.245],[53.858,199.002,2.06,2.698]]});
if(e045SectionRecovery)savedNavigation=e045SectionRecovery.record;
canvas.dataset.e045Section=JSON.stringify({integrated:true,exteriorContact:s569Contact.door.game_id,northExteriorContact:n568Contact.door.game_id,recovered:!!e045SectionRecovery});
startupMark('fortifications-start');
const cityFortifications=await createCityFortifications({layout:wallLayout,world,ground:openGround,objects:sceneryObjects,read,load,addSprites:addStreetSprites,lightAnchors:watchLightAnchors});
startupMark('fortifications-end');
canvas.dataset.fortifications=JSON.stringify(cityFortifications.report());
const mateStreetRecovery=recoverHidePark({world,ground:openGround,store:window.CWP21State.create(localStorage),Chase:window.CWChase,polygon:[],relocated:mateStreetArt.recoveryRects});
if(mateStreetRecovery)savedNavigation=mateStreetRecovery.record;
startupMark('public-paving-start');
// The public paving correction (blocks 70-102 x 69-88) is visual only: no graph or collision
// writes. It tests about a million pixels, so it is painted after startup too (same result,
// checked against the old order); until then the retained ground shows there.
let publicPaving={draw(){},dispose(){},report:()=>({id:'MATE-E042-E043-PUBLIC-GROUND-REWORK301',ready:false,deferred:true})};
const [blockX0,blockY0,blockX1,blockY1]=pavingBlock;
// Project all four corners and start 512 projected pixels before the block enters view.
const pavingLoadView=[28*(blockX0-blockY1)-512,14*(blockX0+blockY0)-512,28*(blockX1-blockY0)+512,14*(blockX1+blockY1)+512];
let publicPavingStarted=false;
const startPublicPaving=()=>{
 if(publicPavingStarted)return;
 publicPavingStarted=true;
 return createBlockCorrection({world,ground:openGround,createCanvas:(w,h)=>{const c=document.createElement('canvas');c.width=w;c.height=h;return c;},texture:images.get('assets/city-paving-v2/cobbles-a.webp'),DOMMatrix,...surfaceWork}).then(surface=>{publicPaving=surface;deferredGround.revision++;canvas.dataset.publicPaving=JSON.stringify(surface.report());}).catch(error=>console.warn('Public paving correction unavailable; retained ground remains visible',error));
};
startupMark('public-paving-end');
canvas.dataset.publicPaving=JSON.stringify(publicPaving.report());
// The Alchemists' painted front wall occupied the former open row y249.
// Preserve the original doorway and migrate only unsafe nearby saved feet/pursuits.
const alchemistsFoundationRecovery=recoverHidePark({world,ground:openGround,store:window.CWP21State.create(localStorage),Chase:window.CWChase,polygon:[],relocated:[[126,248,8,2]]});
if(alchemistsFoundationRecovery)savedNavigation=alchemistsFoundationRecovery.record;
const e025SaveRecovery=recoverE025Patrol({receiver:e025Receiver,world,ground:openGround,store:campaign,Chase:window.CWChase});
if(e025SaveRecovery)savedNavigation=e025SaveRecovery.record;
const smallGodsSaveRecovery=recoverSmallGodsPatrol({receiver:smallGods,world,ground:openGround,store:campaign,Chase:window.CWChase});
if(smallGodsSaveRecovery)savedNavigation=smallGodsSaveRecovery.record;
const sceneryIndex=createSceneryIndex(sceneryObjects);
if(TILE_MODE)sceneTiles=createSceneTiles({query:(bounds,margin)=>sceneryIndex.query(bounds,margin),ready:o=>cityImageDensity.ready(o.im)&&cityImageDensity.ready(o.nightEmission),order:compareSceneDepth,paint:(g,objects,bounds)=>{sceneCtx=g;try{windowLighting.withSceneryClip(bounds,()=>{for(const o of objects)drawLitScenery(o,1);});}finally{sceneCtx=null;}}});
let lastSceneryTrim=-Infinity;
const sceneryInside=([x,y,w,h],b,m)=>x<=b[2]+m&&x+w>=b[0]-m&&y<=b[3]+m&&y+h>=b[1]-m;
function nearbyScenery(bounds,margin){return sceneryIndex.query(bounds,margin).filter(o=>sceneryInside(o.bounds,bounds,margin));}
function sceneryPaintings(bounds,margin,focus){
 const objects=nearbyScenery(bounds,margin).filter(o=>!cityImageDensity.ready(o.im)||!cityImageDensity.ready(o.nightEmission));
 if(!focus)return objects;
 const distanceTo=({bounds:[x,y,w,h]})=>Math.max(x-focus.x,0,focus.x-x-w)**2+Math.max(y-focus.y,0,focus.y-y-h)**2;
 return objects.map(o=>({o,visible:sceneryInside(o.bounds,bounds,0),distance:distanceTo(o)}))
  .sort((a,b)=>Number(b.visible)-Number(a.visible)||a.distance-b.distance).map(({o})=>o);
}
const streetLife=createStreetLife({world,homeMembers:streetLifeHomeMembers,painter:characterPainter,player:()=>player,inView:p=>{const b=currentPlayerView?.bounds;if(!b)return true;const q=project(p);const margin=50/zoom;return q.x>=b[0]-60-margin&&q.x<=b[2]+60+margin&&q.y>=b[1]-20-margin&&q.y<=b[3]+160+margin;},blocked:p=>!!window.CWCityCarts?.occupied(p),contacts:()=>[npc,...(window.CWP21Game?.actors||[]).filter(a=>!a.stoodDown).map(a=>a.p)],limit:LITE?0:LOW_MEMORY&&!FULL_CROWD?3:LOW_MEMORY?8:12});
const streetLifeWarmup=createStreetLifeWarmup(streetLife,{onError:error=>console.warn('Street resident artwork unavailable',error)});
window.CWStreetLife=streetLife;
startupMark('street-life-end');
let cityCarts=null,cartTrafficStarted=false,cartTrafficDisposed=false;
window.CWCityCarts=null;
function startCartTraffic(){
 if(cartTrafficStarted||cartTrafficDisposed||document.hidden)return;
 cartTrafficStarted=true;
 const setup=async()=>{if(cartTrafficDisposed)return;if(document.hidden){cartTrafficStarted=false;return;}
 try{const traffic=await createCityCarts({world,objects:sceneryObjects,data,read,load,view:()=>currentPlayerView,occupants:()=>[freeWalk.foot()||player,npc,...(window.CWP21Game?.actors||[]).filter(a=>!a.stoodDown).map(a=>a.p),...streetLife.actors().map(a=>a.p)],limit:LITE||(LOW_MEMORY&&!FULL_CROWD)?0:LOW_MEMORY?1:2});if(cartTrafficDisposed)traffic.dispose();else window.CWCityCarts=cityCarts=traffic;}catch(error){console.warn('Cart traffic unavailable; existing streets retained',error);}
 };
 // Traffic is optional for the first frame, and heavy setup waits for idle time.
 if(typeof window.requestIdleCallback==='function')window.requestIdleCallback(setup,{timeout:1500});
 else setTimeout(setup,200);
}
document.addEventListener('visibilitychange',()=>{if(document.hidden)cityCarts?.tick(performance.now(),{hidden:true});});
addEventListener('pagehide',e=>{cityCarts?.tick(performance.now(),{hidden:true});if(!e.persisted){cartTrafficDisposed=true;cityCarts?.dispose();}});
addEventListener('pageshow',()=>cityCarts?.tick(performance.now(),{paused:true}));
joinUniversityPublicFootways(world,openGround);
startupMark('services-start');
const worldServices=await buildWorldServices({world,clearPoint:openGround.clearPoint,occupied:streetOccupied,read:p=>read(p.startsWith('../')?p.slice(3):'city-services/'+p)});
startupMark('services-end');
const operaPublicSteps=createOperaPublicSteps({project,texture:images.get('assets/city-paving-v2/flags-a.webp'),createCanvas:(w,h)=>{const c=document.createElement('canvas');c.width=w;c.height=h;return c;}});
let neighbourhoodStreets=null;try{neighbourhoodStreets=createNeighbourhoodStreets({world,ground:openGround,objects:sceneryObjects,images:Object.fromEntries(['cobbles-a','flags-b'].map(n=>[n,images.get('assets/city-paving-v2/'+n+'.webp')]))});}catch(error){console.warn('Neighbourhood street finish unavailable; original ground retained',error);}
startupMark('neighbourhood-end');
let e045Riverfront=null;try{e045Riverfront=await createE045Riverfront({world,ground:openGround,load,images:Object.fromEntries(['flags-b'].map(n=>[n,images.get('assets/city-paving-v2/'+n+'.webp')]))});}catch(error){console.warn('River loading quay unavailable; original river and routes retained',error);}
let e045CourtSurface=null;
try{e045CourtSurface=createCourtSurface({world,clearPoint:openGround.clearPoint,footprints:sceneryObjects.filter(o=>o.rect&&!reservedCollisionModes.includes(o.collisionMode)&&!o.person&&!o.bridgePart&&!['street-lamp','ground-contact'].includes(o.sceneryKind)).map(o=>o.rect),images:Object.fromEntries(['cobbles-a','cobbles-b','flags-a','flags-b'].map(n=>[n,images.get('assets/city-paving-v2/'+n+'.webp')])),DOMMatrix,createCanvas:(w,h)=>{const c=document.createElement('canvas');c.width=w;c.height=h;return c;}});}catch(error){console.warn('E045 court surface unavailable; existing ground retained',error);}
startupMark('surfaces-end');
let recoveredRiverPosition=false;
const palaceBRecovery=palaceB?recoverPalaceBSave(savedNavigation,world,openGround.clearPoint,palaceB.receivers):null;
const e045WorkshopRecovery=e045WorkshopState?.recover(palaceBRecovery?{...savedNavigation,...palaceBRecovery}:savedNavigation);
if(e045WorkshopRecovery?.blocked)throw Error(e045WorkshopRecovery.reason);
const e045PairRecovery=e045PairState?.recover(e045WorkshopRecovery?{...savedNavigation,...e045WorkshopRecovery}:palaceBRecovery?{...savedNavigation,...palaceBRecovery}:savedNavigation);if(e045PairRecovery?.blocked)throw Error(e045PairRecovery.reason);
const e046P03Recovery=e046P03State?.recover(e045PairRecovery?{...savedNavigation,...e045PairRecovery}:e045WorkshopRecovery?{...savedNavigation,...e045WorkshopRecovery}:palaceBRecovery?{...savedNavigation,...palaceBRecovery}:savedNavigation);if(e046P03Recovery?.blocked)throw Error(e046P03Recovery.reason);
const e046P03Record=e046P03Recovery?{...savedNavigation,...e046P03Recovery}:e045PairRecovery?{...savedNavigation,...e045PairRecovery}:e045WorkshopRecovery?{...savedNavigation,...e045WorkshopRecovery}:palaceBRecovery?{...savedNavigation,...palaceBRecovery}:savedNavigation;
const e046P04P05Recovery=e046P04P05State?.recover(e046P03Record);if(e046P04P05Recovery?.blocked)throw Error(e046P04P05Recovery.reason);
const e046P04P05Record=e046P04P05Recovery?{...savedNavigation,...e046P04P05Recovery}:e046P03Record;
const e046P06Recovery=e046P06State?.recover(e046P04P05Record);
if(savedNavigation){let position=e046P06Recovery?.position??e046P04P05Recovery?.position??e046P03Recovery?.position??e045PairRecovery?.position??e045WorkshopRecovery?.position??palaceBRecovery?.position??savedNavigation.position;const record={version:7,position,visited:savedNavigation.visited};if(!validSave(record,world)&&Array.isArray(position)&&position.length===3&&position.slice(0,2).every(Number.isFinite)&&!waterCollision.standClear(position,position[2])){const safe=waterCollision.recover(position);if(safe&&validSave({...record,position:safe},world)){position=safe;record.position=safe;recoveredRiverPosition=true;}}if(validSave(record,world)){player=position.slice();steps=Number.isSafeInteger(savedNavigation.steps)?savedNavigation.steps:0;visits=new Set(savedNavigation.visited);follow=true;zoom=DEFAULT_CITY_ZOOM;}}
let manualHUDDirty=false;
let viewDragVector=[0,0];
let viewDragSector=null;
startupMark('recovery-end');
const freeWalk=createFreeWalk(world,{steer:palacePassageAnchors.length?palacePassageDrag:undefined,clearPoint:openGround.clearPoint,stepMS:WALK_STEP_MS,screenSpeed:true,maxFrameDeltaMs:CWLocomotion.profile.maxDeltaMS,occupied:streetOccupied,onCell:p=>{player=p;manualHUDDirty=true;},onStep:n=>{steps+=n;manualHUDDirty=true;}});
tapPlanner=createTapRoutePlanner({world,position:()=>player,blocked:()=>document.hidden||blockedModal(),captureOccupied:()=>{const cell=key(npc.slice(0,2));return p=>key(p.slice(0,2))===cell;},onRoute:(path,meta)=>{routePursuit=false;if(path.length&&meta.startFoot){characterPainter.routeFrom(player,meta.startFoot,'player',performance.now());freeWalk.clear();}route=path;tapRouteGoal=path.at(-1)?.slice()||null;tapRouteMeta=meta;routeNotice=meta.notice;lastMove=-Infinity;routeStepMS=WALK_STEP_MS;follow=true;if(!meta.quiet&&!(meta.keepMessage&&path.length))tell(path.length?meta.arrivalMessage||'Walking to the selected point. Drag anywhere to take control.':'You are at the approach.');update();},onCancel:()=>update(),onFailure:meta=>{blocked++;tapRouteGoal=null;tapRouteMeta=null;tell(meta.failureMessage||(closedGround?.isClosed(meta.point)?'That ground is walled off. Stay on this side of the wall.':!world.members.has(key(meta.point))&&!world.wet(meta.point)&&!world.solid.has(key(meta.point))?'You cannot walk on that ground yet. Choose a path, courtyard or open verge.':'No open route reaches that point. Walls, water and closed gates block the way.'));update();},onError:(error,meta)=>{tapRouteGoal=null;tapRouteMeta=null;console.warn('Tap route search did not finish',error);tell(meta?.errorMessage||'The route could not finish. Tap another open point.');update();}});

function updateManualHUD(){if(manualHUDDirty){manualHUDDirty=false;update();}}
const savedCityFoot=e046P06Recovery?.cityFoot??e046P04P05Recovery?.cityFoot??e046P03Recovery?.cityFoot??e045PairRecovery?.cityFoot??e045WorkshopRecovery?.cityFoot??palaceBRecovery?.cityFoot??savedNavigation?.cityFoot;
if(Array.isArray(savedCityFoot)&&savedCityFoot[2]===player[2])freeWalk.reset(player,savedCityFoot,performance.now());
function engageManual(){const now=performance.now(),foot=freeWalk.foot()||characterPainter.position(player,'player',now);stopMapTravel();freeWalk.reset(player,foot,now);player=freeWalk.anchor();follow=true;}
function stopManualMovement(){tapPlanner?.cancel();tapRouteGoal=null;tapRouteMeta=null;viewDragVector=[0,0];viewDragSector=null;canvas.dataset.dragWalking='false';route=[];routeNotice=false;arrival=null;streetStepper.reset();freeWalk.stop(performance.now());updateManualHUD();}
function driveViewDrag({x,y}){
 // Use the approved phone controller's 44px radius and centre-zone profile.
 const deadZone=44*(viewDragVector.some(Boolean)?CWLocomotion.profile.stopZone:CWLocomotion.profile.startZone);
 if(Math.hypot(x,y)<deadZone){stopManualMovement();return;}
 viewDragSector=window.CWJoystick.sector(x,y,viewDragSector);
 const vector=window.CWJoystick.plan(viewDragSector,'street')[0];
 viewDragVector=vector;canvas.dataset.dragWalking='true';freeWalk.drive(vector,performance.now());updateManualHUD();
}
windowLighting.registerScene(sceneryObjects);
// Shared bridge/street cells already have the continuous city paving.
// The old diamond fallback would paint a hard patch over that landing.
const roadTiles=[...world.members].filter(([,ids])=>bridgeFallbackCell(ids)).map(([k,ids])=>({p:k.split(',').map(Number),ids}));
const groundCache=/[?&]groundtiles=1(&|$)/.test(location.search)?new GroundTiles():new GroundFrameCache(LOW_MEMORY?{margin:96,maxPixels:2*1048576,refreshMS:2500}:{margin:128,maxPixels:8*1048576,refreshMS:600});if(/[?&]noscroll=1(&|$)/.test(location.search))groundCache.scroll=false; // compare against whole-picture repaints
const groundSources=[ground,conceptGround,shadesGround,bankPainter,hideParkArt.ground,deferredGround,countryside?.painter].filter(Boolean);
let lastSceneryPrefetch=-Infinity,lastSceneryView=null;
// Full debug snapshots serialize city-wide state; keep that work off most phone paints.
const diagnosticsInterval=LOW_MEMORY?2000:500,routeProjection=new WeakMap();
let lastDiagnostics=-Infinity,lastSceneryStatus=-Infinity,lastGroundPump=0,lastBridgeView=null,lastBridgeResolution=null,bridgeObjectKey='',cachedBridgeObjects=[];
function drawRoadTile({p,ids},view,g=ctx){const q=project(p);if(q.x+45<view[0]||q.x-45>view[2]||q.y+35<view[1]||q.y-35>view[3])return;const im=images.get(pathDS+'graphics/terrain/worn-'+Math.abs((p[0]*17+p[1]*11)%4)+'.png');g.save();const d=diamond(p);g.beginPath();d.forEach((p,i)=>i?g.lineTo(p.x,p.y):g.moveTo(p.x,p.y));g.closePath();g.clip();g.drawImage(im,q.x-28,q.y-14,56,28);g.fillStyle=ids.has('RC1')?'#d6bc7b25':'#bcab7915';g.fill();g.restore();}
function paintTerrain(g,view){
 const resolution=zoom<.25?.25:zoom<.5?.5:1;
 pavingUnderlay.drawLand(g,view);cityFootways.drawLand(g,view);pavingUnderlay.streets(g,view,g=>{pavingUnderlay.draw(g,view);
 for(const court of infill.privateCourts){const [x,y,w,h]=court.rect;for(let yy=y;yy<y+h;yy++)for(let xx=x;xx<x+w;xx++){const q=project([xx,yy]);if(q.x+30<view[0]||q.x-30>view[2]||q.y+16<view[1]||q.y-16>view[3])continue;g.save();const a=diamond([xx,yy]);g.beginPath();a.forEach((p,i)=>i?g.lineTo(p.x,p.y):g.moveTo(p.x,p.y));g.closePath();g.clip();g.drawImage(images.get(pathDS+'graphics/terrain/worn-'+Math.abs((xx+yy)%4)+'.png'),q.x-28,q.y-14,56,28);g.fillStyle='#43382b30';g.fill();g.restore();}}
 ground.update(view,resolution);ground.draw(g);
 if(shadesGround){shadesGround.update(view,resolution);shadesGround.draw(g);}
 });
 // Mark-approved city finish replaces the old blanket University ground.
 // Bespoke yard/court paintings remain in their scenery packs.
 universityCampus.drawGround(g);
 e045PairGround?.draw(g,view);
 if(LOW_MEMORY&&!publicPavingStarted&&intersects(view,pavingLoadView))startPublicPaving();
 publicPaving.draw(g,view);
 cityFootways.draw(g,view);
 // A connected court course must survive the generic public-cell paving.
 // Its cached alpha excludes named street bands and every current reservation.
 e045CourtSurface?.draw(g,view);
 neighbourhoodStreets?.draw(g,view);
 // Fields go over any paving outside the wall's outer face (the city land paints cobbles out there).
 if(countryside){countryside.painter.update(view);g.save();const out=new Path2D(),c=[[7.5-.45,4.5-.45],[241.5+.45,4.5-.45],[241.5+.45,342.5+.45],[7.5-.45,342.5+.45]].map(project);
  out.rect(view[0]-64,view[1]-64,view[2]-view[0]+128,view[3]-view[1]+128);out.moveTo(c[0].x,c[0].y);for(const q of c.slice(1))out.lineTo(q.x,q.y);out.closePath();g.clip(out,'evenodd');countryside.painter.draw(g);g.restore();}
 cityFortifications.drawGround(g);
 atlasStreetSurface?.draw(g,view);
 hideParkArt.draw(g,view,resolution);
 operaPublicSteps.draw(g,view);
 palacePrecinct.drawGround(g);
 paintedShoplane?.draw(g,view);
 mateStreetArt.drawGround(g,view);
 riverPainter.draw(g,images.get('assets/campaign-quay-v12/river_ankh_silty_water.webp'),view);
 e045Riverfront?.draw(g,view);
 for(const tile of roadTiles)drawRoadTile(tile,view,g);
 neighbourhoodStreets?.drawJunction(g,view);
 bankPainter.update(view,resolution);bankPainter.draw(g);quayWalls.draw(g,view);
 for(const o of quarterObjects){if(!intersects([o.bounds[0],o.bounds[1],o.bounds[0]+o.bounds[2],o.bounds[1]+o.bounds[3]],view))continue;const [x,y,w,h]=o.rect;polygon([[x-.5,y-.5],[x+w+.2,y-.5],[x+w+.2,y+h+.1],[x-.5,y+h+.1]].map(project),'#1b1b1648',null,g);}
 const shadow=images.get('assets/city-v07/watch_ground_contact_shadow.exact.webp');g.drawImage(shadow,origin.x-93,origin.y-135);
}
function terrainVersion(){return groundSources.map(p=>p.revision).join(':')+':'+(document.documentElement.dataset.groundVariant||'');}
addEventListener('pagehide',e=>{if(!e.persisted){groundCache.dispose();publicPaving.dispose();hideParkArt.dispose();operaPublicSteps.dispose();e045CourtSurface?.dispose();pavingUnderlay.dispose();cityFootways.dispose();windowLighting.dispose();}});
function refreshCityClock(){
 const now=Date.now(),slot=Math.floor(now/1000);
 if(slot===clockSlot)return;
 clockSlot=slot;
 const state=window.CWP21State.create(localStorage).read().state;
 cityClock=campaignClock(LITE?'?lighting-preview=day':location.search,state,now);
 $('city-version').textContent=(cityClock.preview?'LIGHTING PREVIEW · ':'ANKH-MORPORK · ')+cityClock.time+' · '+cityClock.phase;
 updateImpClock($('cw-phone-more-open'),cityClock.preview?campaignClock('',state,now):cityClock);
 canvas.dataset.clock=JSON.stringify(cityClock);
}
// Keep Build 533's pairwise semantics. They are antisymmetric but can form
// cycles (e.g. two roofs with crossed extents and a person). Only use insertion
// when the cached scenery and the current movers admit the same stable order.
const sceneDepth=o=>o.person?o.p[0]+o.p[1]:o.rect[0]+o.rect[1]+o.rect[2]+o.rect[3];
function compareSceneDepth(a,b){
 if(a===b)return 0;
 if(!!a.person!==!!b.person){
  const actor=a.person?a:b,object=a.person?b:a;
  return (inFront(actor.p,object)?1:-1)*(a.person?1:-1);
 }
 if(a.bridgePart&&b.bridgePart&&a.edge===b.edge)return a.order-b.order;
 return sceneDepth(a)-sceneDepth(b);
}
function upperDepth(values,x,strict=false){
 let lo=0,hi=values.length;
 while(lo<hi){const mid=(lo+hi)>>>1;if(values[mid]<x||(!strict&&values[mid]===x))lo=mid+1;else hi=mid;}
 return lo;
}
function createRenderDepthCache(compare,front){
 let cache=null;
 function prepare(query,bridgeKey,visible){
  if(cache?.query===query&&cache.bridgeKey===bridgeKey&&cache.visible.length===visible.length&&
     visible.every((o,i)=>o===cache.visible[i]))return cache;
  const ordered=visible.slice().sort(compare), authored=new Map(visible.map((o,i)=>[o,i]));
  const safe=(a,b)=>{const c=compare(a,b);return c<0||(c===0&&authored.get(a)<authored.get(b));};
  const ordinary=ordered.every(o=>!o.bridgePart&&!o.e045DepthContract&&o.rect?.length>=4&&o.rect.slice(0,4).every(Number.isFinite));
  const stable=ordinary||ordered.every((a,i)=>ordered.every((b,j)=>j<=i||safe(a,b)));
  // A regular roof's relation can change only when a foot crosses an x or y
  // extent. Cache the insertion slot (including a detected cycle) per cell of
  // that partition, without rounding or approximating the actor position.
  const extents=axis=>[...new Set(ordered.map(o=>o.rect[axis]+o.rect[axis+2]-.5))].sort((a,b)=>a-b);
  cache={query,bridgeKey,visible,ordered,ordinary,stable,xs:ordinary?extents(0):[],ys:ordinary?extents(1):[],
   depths:ordinary?ordered.map(sceneDepth):[],slots:new Map(),legacyOrders:new Map(),guildLampFront:new Map(),sprites:{
    guild:ordered.some(o=>o.landmark?.guild_exterior),bridges:ordered.filter(o=>o.bridgePart),
    e045:ordered.some(o=>(o.id==='E045-WEST-COMPOSITION-P01'||o.id==='E045-WEST-COMPOSITION-P02')&&o.e045DepthContract?.id===o.id),
   }};
  return cache;
 }
 function insert(c,movers){
  if(!c.stable)return null;
  const {ordered,ordinary,slots}=c;
  function actorSlot(o){
   // inFront uses strict >. Exact boundary values belong on the lower side.
   const bucket=ordinary?upperDepth(c.xs,o.p[0],true)+':'+upperDepth(c.ys,o.p[1],true):null;
   if(bucket!==null&&slots.has(bucket))return slots.get(bucket);
   let limit=ordered.length;
   for(let i=0;i<ordered.length;i++)if(!front(o.p,ordered[i])){if(limit===ordered.length)limit=i;}else if(limit!==ordered.length){limit=-1;break;}
   if(bucket!==null){if(slots.size>=512)slots.clear();slots.set(bucket,limit);}
   return limit;
  }
  function cartSlot(o){
   if(ordinary)return upperDepth(c.depths,sceneDepth(o));
   let at=ordered.length;
   for(let i=0;i<ordered.length;i++)if(compare(o,ordered[i])<0){if(at===ordered.length)at=i;}else if(at!==ordered.length)return -1;
   return at;
  }
  const moving=movers.map((o,index)=>({o,index,slot:o.person?actorSlot(o):cartSlot(o)}));
  if(moving.some(a=>a.slot<0))return null;
  moving.sort((a,b)=>a.slot-b.slot||compare(a.o,b.o)||a.index-b.index);
  for(let i=0;i<moving.length;i++)for(let j=i+1;j<moving.length;j++){
   const a=moving[i],b=moving[j],d=compare(a.o,b.o);
   if(!(d<0||(d===0&&a.index<b.index)))return null;
  }
  const render=[];let i=0;
  for(const {o,slot} of moving){while(i<slot)render.push(ordered[i++]);render.push(o);}
  while(i<ordered.length)render.push(ordered[i++]);
  return render;
 }
 function legacy(c,movers){
  const original=[...c.visible,...movers];
  if(!c.ordinary||movers.some(o=>o.bridgePart||!Number.isFinite(sceneDepth(o))))return {render:original.sort(compare),mode:'legacy-cycle'};
  // Even a cyclic scene can reuse the exact legacy permutation when *all*
  // comparator results are unchanged. Include the cart's exact depth ties.
  const signs=[];
  for(let i=0;i<movers.length;i++)for(let j=i+1;j<movers.length;j++)signs.push(Math.sign(compare(movers[i],movers[j])));
  const key=movers.map(o=>o.person?'p'+upperDepth(c.xs,o.p[0],true)+':'+upperDepth(c.ys,o.p[1],true):
   'c'+upperDepth(c.depths,sceneDepth(o),true)+':'+upperDepth(c.depths,sceneDepth(o))).join(',')+'|'+signs.join(',');
  const prior=c.legacyOrders.get(key);
  if(prior)return {render:prior.map(i=>original[i]),mode:'cached-legacy'};
  const indices=new Map(original.map((o,i)=>[o,i])),render=original.slice().sort(compare);
  if(indices.size===original.length){
   if(c.legacyOrders.size>=128)c.legacyOrders.clear();
   c.legacyOrders.set(key,render.map(o=>indices.get(o)));
  }
  return {render,mode:'legacy-cycle'};
 }
 function guildFront(c){
  // Cache only fixed lamp/Guild plane relations. The stock pass still samples
  // live alpha in the original order (resident culling relies on those reads).
  if(!c.lampFeet)c.lampFeet=new Set(c.ordered.filter(o=>o.sceneryKind==='street-lamp').map(o=>o.p));
  return (p,o)=>{
   if(!o.landmark?.guild_exterior||!c.lampFeet.has(p))return front(p,o);
   let relations=c.guildLampFront.get(p);
   if(!relations)c.guildLampFront.set(p,relations=new Map());
   if(!relations.has(o))relations.set(o,front(p,o));
   return relations.get(o);
  };
 }
 return {prepare,insert,legacy,guildFront};
}
const sceneSortCache=createRenderDepthCache(compareSceneDepth,inFront);
function createSceneFrameProfile(mode){
 const cap=600,frames=[];let previous=null,markAt=0,marks={},scenes={},cursor=0;
 const summarize=list=>{const values=list.filter(Number.isFinite).sort((a,b)=>a-b);return values.length?{n:values.length,median:+values[Math.floor((values.length-1)*.5)].toFixed(2),p95:+values[Math.floor((values.length-1)*.95)].toFixed(2)}:null;};
 return {begin(){markAt=performance.now();marks={};},
  mark(name){const t=performance.now();marks[name]=t-markAt;markAt=t;},
  scene(name,ms){scenes[name]=(scenes[name]||0)+1;marks.sceneOrder=ms;},
  record(now,cpu){frames[cursor]={cpu,interval:previous===null?null:now-previous,marks};previous=now;cursor=(cursor+1)%cap;},
  reset(){frames.length=0;cursor=0;previous=null;scenes={};},
  report(){const painted=frames.filter(f=>!Object.hasOwn(f.marks,'paint-skipped'));
   const names=[...new Set(painted.flatMap(f=>Object.keys(f.marks)))];
   return {mode,window:cap,frameIntervalMS:summarize(frames.map(f=>f.interval)),paintedCPUms:summarize(painted.map(f=>f.cpu)),
    paintPhasesMS:Object.fromEntries(names.map(k=>[k,summarize(painted.map(f=>f.marks[k]))])),scenes:{...scenes}};}
 };
}
if(['baseline','candidate','audit'].includes(sceneProfileParams.get('sceneProfile'))&&!window.CWFrameProfile)
 window.CWFrameProfile=createSceneFrameProfile(sceneProfileParams.get('sceneProfile'));
function frame(now){if(document.hidden){cityCarts?.tick(now,{hidden:true});return;}refreshCityClock();const paused=blockedModal();if(paused){stopMapTravel();mapPointer.cancel();}if(paused&&canvas.dataset.ready==='true'){streetLifeWarmup.tick(now,{paused:true});cityCarts?.tick(now,{paused:true});return;}const t=performance.now(),profile=window.CWFrameProfile;profile?.begin();if(!paused){
  // Sample the live foot before actors/camera. The existing timer keeps motion
  // running between sparse WebView paints; one monotonic clock prevents double
  // travel when its tick and this sample arrive together. RAF timestamps may
  // predate the latest input/timer event, so use the current callback time too.
  freeWalk.advance(Math.max(now,performance.now()),viewDragVector.some(Boolean)?viewDragVector:cityJoystick.vector());
  if(route.length&&now-lastMove>=routeStepMS){lastMove=nextWalkTick(lastMove,routeStepMS,now);const n=route[0],move=acceptStreetStep(world,player,n,{occupied:streetOccupied,stepMS:WALK_STEP_MS,screenSpeed:true});if(!move&&holdForPassing(now))update();else if(!move){const target=route.at(-1);if(tapRouteGoal)tapRoute(target.slice(0,2),target[2],{quiet:true,notice:routeNotice,arrivalMessage:tapRouteMeta?.arrivalMessage,failureMessage:tapRouteMeta?.failureMessage,errorMessage:tapRouteMeta?.errorMessage});else{route=streetPathPast(target.slice(0,2),target[2])||[];if(!route.length)tell('The way is blocked. Choose another open point.');update();}}else{routeBlocked=null;characterPainter.acceptMove(player,move.position,'player',lastMove,move.duration);routeStepMS=characterPainter.duration('player')??move.duration;player=route.shift();if(move.duration>0)steps++;if(!route.length){tapRouteGoal=null;tapRouteMeta=null;if(routeNotice){arrival=player.slice();routeNotice=false;}}update();}}
  if(!window.CWP21Game&&now-lastNPC>420){lastNPC=now;if(!npcRoute.length){const stops=[local([9,3]),local([9,4]),local([-5,4]),local([-5,3])];npcRoute=pathBetween({...world,neighbours:s=>world.neighbours(s).filter(n=>key(n.slice(0,2))!==key(player.slice(0,2)))},npc,stops[npcStop++%stops.length],'RC1')||[];}if(npcRoute.length){if(key(npcRoute[0].slice(0,2))!==key(player.slice(0,2)))npc=npcRoute.shift();else npcRoute=[];}canvas.dataset.npc=stateKey(npc);}
 }
 streetLifeWarmup.tick(now,{paused,night:cityClock.darkness>.35});
 if(now-streetLifeReportAt>1000){streetLifeReportAt=now;canvas.dataset.streetLife=JSON.stringify(streetLife.report());canvas.dataset.cartTraffic=JSON.stringify(cityCarts?.report()||{ready:false});}
 const foot=freeWalk.foot();updateManualHUD();if(!paused&&now-streetCheckpointAt>=2500)checkpointStreet(now);const renderPlayer=foot?characterPainter.place(foot,'player',now,freeWalk.moving()):characterPainter.position(player,'player',now,paused),renderNPC=characterPainter.position(npc,'colon',now,paused);
 if(arrival&&stateKey(arrival)===stateKey(player)&&distance(renderPlayer,arrival)<.001){arrival=null;const d=nearDoor();tell(d?'Arrived at '+d.name+'.':'You have reached the selected point.');}
 profile?.mark('motion');if(!phoneBudget.shouldPaint(now,{force:canvas.dataset.ready!=='true'})){profile?.mark('paint-skipped');profile?.record(now,performance.now()-t);return;}const r=canvasSize,pov=project(renderPlayer);follow=true;cameraMode='follow';cam={x:pov.x,y:pov.y-45};currentPlayerView={center:{...cam},bounds:[cam.x-r.width/(2*zoom),cam.y-r.height/(2*zoom),cam.x+r.width/(2*zoom),cam.y+r.height/(2*zoom)]};cityCarts?.tick(now,{paused,hidden:document.hidden});ctx.clearRect(0,0,r.width,r.height);const bg=ctx.createLinearGradient(0,0,r.width,r.height);bg.addColorStop(0,'#847c67');bg.addColorStop(1,'#514d43');ctx.fillStyle=bg;ctx.fillRect(0,0,r.width,r.height);ctx.save();ctx.translate(r.width/2,r.height*.5);ctx.scale(zoom,zoom);ctx.translate(-cam.x,-cam.y);
 if(LOW_MEMORY&&(!lastSceneryView||now-lastSceneryPrefetch>=250||lastSceneryView.width!==r.width||lastSceneryView.height!==r.height||lastSceneryView.zoom!==zoom||Math.hypot(cam.x-lastSceneryView.x,cam.y-lastSceneryView.y)>=64)){
  lastSceneryPrefetch=now;lastSceneryView={...cam,width:r.width,height:r.height,zoom};
  cityImageDensity.prefetch(sceneryPaintings(currentPlayerView.bounds,192,cam),{maxPending:8}).catch(()=>{});
 }
 if(LOW_MEMORY&&now-lastSceneryTrim>=1000){lastSceneryTrim=now;cityImageDensity.trim(nearbyScenery(currentPlayerView.bounds,Math.max(256,50/zoom)));}
 if(now-lastGroundPump>1000){lastGroundPump=now;for(const painter of groundSources)if(painter.errors.size)painter.pump();}
 groundCache.draw(ctx,{camera:cam,zoom,width:r.width,height:r.height,pixelRatio:r.pixelRatio,version:terrainVersion,paint:paintTerrain,now});
 ctx.save();ctx.setTransform(r.pixelRatio,0,0,r.pixelRatio,0,0);shadeNight(ctx,r.width,r.height,cityClock.darkness);ctx.restore();
 profile?.mark('ground');
 if(cityGuide){cityGuide.update(now);cityGuide.drawArrow(cam,zoom,r.width,r.height);}
 if(groundErrorReported){const g=ground.report();if(!g.errors.length&&!g.pending&&g.visibleReady===g.visible){groundErrorReported=false;if($('city-message').textContent==='Some street paintings could not load. The patrol is available; the paintings will retry.')tell('Street paintings are ready. Follow the paving to continue the patrol.');}}
 const view=currentPlayerView.bounds,resolution=zoom<.25?.25:zoom<.5?.5:1;
 if(!lastBridgeView||lastBridgeResolution!==resolution||view[0]<lastBridgeView[0]||view[1]<lastBridgeView[1]||view[2]>lastBridgeView[2]||view[3]>lastBridgeView[3]){lastBridgeView=[view[0]-96,view[1]-96,view[2]+96,view[3]+96];lastBridgeResolution=resolution;bridgePainter.update(lastBridgeView,resolution);}
 if(bridgePainter.errors.size&&now-lastGroundPump<17)bridgePainter.pump();
 const bridgeKey=bridgePainter.revision+':'+bridgePainter.resolution+':'+lastBridgeView.join(',');
 if(bridgeKey!==bridgeObjectKey){cachedBridgeObjects=bridgePainter.objects(pixels);bridgeObjectKey=bridgeKey;}
 const bridgeObjects=cachedBridgeObjects;
 // Mark 29 Nov 2026: no dotted route line either. ?routeline=1 brings it back.
 if(route.length&&SHOW_ROUTE_LINE){
  ctx.strokeStyle='#f5d584';ctx.lineWidth=2;ctx.setLineDash([5,6]);ctx.beginPath();ctx.moveTo(pov.x,pov.y);
  for(const step of route){let q=routeProjection.get(step);if(!q){q=project(step);routeProjection.set(step,q);}ctx.lineTo(q.x,q.y);}
  ctx.stroke();ctx.setLineDash([]);
 }
 profile?.mark('walls-bridges');const sceneryQuery=sceneryIndex.query(currentPlayerView.bounds,50/zoom),list=[...sceneryQuery,...bridgeObjects].filter(o=>visible(o.bounds,r)&&cityImageDensity.ready(o.im)&&cityImageDensity.ready(o.nightEmission)),actors=[{id:'player',p:renderPlayer,person:true},...(actorVisible(renderNPC,r)?[{id:'colon',p:renderNPC,person:true}]:[])];
 window.CWP21Game?.updatePartner(now,renderPlayer);const extra=(window.CWP21Game?.actors||[]).filter(a=>!a.stoodDown&&a.id!=='colon'&&actorVisible(a.p,r)).map(a=>({id:a.id,p:a.exactFoot?characterPainter.place(a.p,a.id,now,!paused&&a.moving):['patrol-partner','chase-suspect','patrol-detainee','delivery-runner'].includes(a.id)?characterPainter.position(a.p,a.id,now,paused):a.p,person:true})),residents=streetLife.actors().filter(a=>actorVisible(a.p,r));
 // Background residents use roof depth and can be culled behind opaque scenery.
 const op=cutaways(list,[...actors,...extra].map(a=>a.p),renderPlayer);
 const carts=cityCarts?.actors()||[],movers=[...actors,...extra,...carts,...residents],sceneStart=profile?performance.now():0;
 const depthState=sceneBaseline?null:sceneSortCache.prepare(sceneryQuery,bridgeObjectKey,list);
 let render=depthState&&sceneSortCache.insert(depthState,movers),sceneMode=render?'cached':sceneBaseline?'baseline':'legacy-cycle';
 if(!render){
  if(depthState){const exact=sceneSortCache.legacy(depthState,movers);render=exact.render;sceneMode=exact.mode;}
  else render=[...list,...movers].sort(compareSceneDepth);
 }
 if(sceneAudit&&sceneMode!=='legacy-cycle'){
  const expected=[...list,...movers].sort(compareSceneDepth);
  if(!render.every((o,i)=>o===expected[i])){render=expected;sceneMode='audit-mismatch';}
 }
 profile?.scene?.(sceneMode,performance.now()-sceneStart);
 const sprites=depthState?.sprites;
 if(!sprites||sprites.guild)constrainGuildActorOrder(render,{project,inFront:depthState?sceneSortCache.guildFront(depthState):inFront,alphaAt,height:a=>a.id==='player'?window.CWCharacters.height(characterPainter.playerMeta,characterPainter.playerKey):58});
 if(!sprites||sprites.bridges.some(bridge=>movers.some(o=>o.person&&bridgeDeckContains(o.p,bridge))))orderBridgeActors(render);
 const e045PairOrder=(!sprites||sprites.e045)?constrainE045PairOrder(render):{applied:false,moves:[],blocked:[]};
 if(!sprites||residents.length||movers.some(o=>o.streetLife))constrainResidentDepth(render,{
  boundsFor:resident=>characterPainter.residentBounds(resident.id,project(resident.p)),
  inFront,isStructure:cityCutawayEligible,
  fullyCovers:(object,[left,top,width,height])=>{
   if(!object.im||(object.paint&&object.paint!==object.im)||object.sampleAlpha||
      !object.alpha?.coversCachedOpaqueRect||
      op.get(object.id)!==1||bridgeCutawayMasks.has(object.id))return false;
   const [x,y,w,h]=object.bounds;
   const sx=object.im.width/w,sy=object.im.height/h;
   // Include the smoothing footprint at the sprite edge.
   return object.alpha.coversCachedOpaqueRect((left-x)*sx-2,(top-y)*sy-2,
      (left+width-x)*sx+2,(top+height-y)*sy+2);
  }
 });
 // A cyclic scenery sort can put an officer on top of a wall despite its cutaway.
 // Use the same foreground mask that makes the officer visible through that wall.
 if(bridgeCutawayMasks.size){
  for(const actor of [...actors,...extra]){
   if(actor.id!=='player'&&actor.id!=='patrol-partner')continue;
   const actorIndex=render.indexOf(actor);
   const foot=project(actor.p);
   for(let i=0;i<actorIndex;i++){
    const wall=render[i];
    if(!wall.cityFortification||inFront(actor.p,wall))continue;
    const masks=bridgeCutawayMasks.get(wall.id);
    if(!masks?.some(mask=>localCutawayContains(mask,{x:foot.x,y:foot.y-28})))continue;
    render.splice(actorIndex,1);
    render.splice(i,0,actor);
    break;
   }
  }
 }
 const watchSquarePanning=LOW_MEMORY&&distance(renderPlayer,base)<=17;
 windowLighting.beginFrame(cityClock.darkness,{...r,reusePanningTiles:watchSquarePanning,fixedPanningTiles:LOW_MEMORY&&!watchSquarePanning,timeMs:now,reducedMotion:lampMotionPreference.matches,zoom,camera:cam,objects:render,opacities:op,playerLight:project(renderPlayer)});windowLighting.drawGround(ctx);profile?.mark('visibility-cutaway-sort');
 // Phones: lay down ready-made scenery tiles, then draw only what is live (city-scene-tiles.mjs).
 const tileStatic=o=>!o.person&&!o.cart&&!o.bridgePart&&!o.paint&&!!(o.im||o.points)&&!bridgeCutawayMasks.has(o.id)&&(op.get(o.id)??1)>=.999;
 const tileState=sceneTiles&&!window.__cwTilesOff?sceneTiles.frame({camera:cam,zoom,width:r.width,height:r.height,pixelRatio:r.pixelRatio,night:Math.round(Math.round(Math.max(0,Math.min(1,cityClock.darkness))*100)/100*20)/20,isStatic:tileStatic,now}):null;
 const drawMover=o=>{if(o.cart){windowLighting.drawActor(ctx,g=>cityCarts.draw(g,o),{imageBounded:true});}else{const id=o.id==='player'?'watch-recruit':o.id;windowLighting.drawActor(ctx,g=>person(o.p,id,now,g),{imageBounded:true});if(o.id==='player')windowLighting.drawPlayerLantern(ctx);}};
 if(tileState){
  sceneTiles.draw(ctx,tileState);
  // Anything drawn live marks its area; a tiled building in front of that area is drawn again on top.
  const live=[];let redrawn=0;
  for(const o of render){
   if(o.cart||o.person){drawMover(o);const q=project(o.p);live.push(o.bounds||[q.x-45,q.y-125,90,135]);}
   else if(!tileStatic(o)){drawLitScenery(o,op.get(o.id));live.push(o.bounds);}
   else if(live.some(b=>sceneTiles.overlaps(b,o.bounds))){drawLitScenery(o,op.get(o.id));live.push(o.bounds);redrawn++;}
  }
  tileFrame={tiled:true,live:live.length,redrawn,objects:render.length};
 }else{for(const o of render)if(o.cart||o.person)drawMover(o);else drawLitScenery(o,op.get(o.id));tileFrame={tiled:false,objects:render.length};}
 window.CWP21Game?.newspaperSellers?.drawLabels(ctx,project,zoom);window.CWP21Game?.dibbler?.drawLabels(ctx,project,zoom);
 // Door signs are painted after night compositing for consistent readability.
 placeActionPrompt($('city-use'),{label:$('city-use').textContent.trim(),player:renderPlayer,playerHeight:window.CWCharacters.height(characterPainter.playerMeta,characterPainter.playerKey),npc:renderNPC,actors:window.CWP21Game?.actors||[],door:nearDoor(),workshop:dimwellWorkshop?.landing,project,width:r.width,height:r.height,camera:cam,zoom});
 const pp=project(renderPlayer),playerMarkerOccluded=list.some(o=>e046P06ForegroundOccludesMarker(o,renderPlayer,inFront(renderPlayer,o)));if(!playerMarkerOccluded){ctx.strokeStyle='#f3cf7c';ctx.lineWidth=1.3;ctx.beginPath();ctx.ellipse(pp.x,pp.y,14,6,0,0,Math.PI*2);ctx.stroke();}ctx.restore();
 windowLighting.composite(ctx);
 ctx.save();ctx.translate(r.width/2,r.height*.5);ctx.scale(zoom,zoom);ctx.translate(-cam.x,-cam.y);
 /* Mark 29 Nov 2026: no lantern trail on the ground; the arrow and step count are enough. */
 visibleEntranceDoors=[];for(const {door,point,near} of visibleEntranceMarkers(doorMarkerIndex,{camera:cam,zoom,width:r.width,height:r.height,player:renderPlayer,canEnter:canEnterDoor})){drawEntranceSign(ctx,point,zoom,{near});visibleEntranceDoors.push(door);}
 if(treacleFrontage)drawTreacleApproachLabels(ctx,{world,player:renderPlayer,activeDoor:nearDoor(),project,camera:cam,width:r.width,height:r.height,zoom});
 ctx.restore();window.CWPatrolConversations?.frame({now,paused,project,camera:cam,zoom,width:r.width,height:r.height,actors:render});if(now-lastSceneryStatus>=500){lastSceneryStatus=now;const sceneryStatus=cityImageDensity.report(),sceneryWarning='Some building paintings could not load. They will retry; your saved patrol is unchanged.';if(sceneryStatus.errors.length&&!sceneryErrorReported){sceneryErrorReported=true;tell(sceneryWarning);}else if(!sceneryStatus.errors.length&&sceneryErrorReported){sceneryErrorReported=false;if($('city-message').textContent===sceneryWarning)tell('Building paintings are ready.');}}if(!canvas.dataset.playerView||now-lastDiagnostics>=diagnosticsInterval){canvas.dataset.playerView=JSON.stringify({cameraLocked:true,fog:false,culling:"viewport",bounds:currentPlayerView.bounds,renderedScenery:list.length,totalScenery:sceneryObjects.length,renderedActors:actors.length+extra.length,center:currentPlayerView.center});}profile?.mark('actors-scenery');frameCost=performance.now()-t;
 if(now-lastDiagnostics>=diagnosticsInterval){lastDiagnostics=now;canvas.dataset.sceneTiles=JSON.stringify({on:!!sceneTiles,frame:tileFrame,...(sceneTiles?.report()||{})});canvas.dataset.e045PairDepth=JSON.stringify(e045PairOrder);canvas.dataset.sceneryIndex=JSON.stringify(sceneryIndex.report());canvas.dataset.bridgeOrder=JSON.stringify(render.filter(o=>o.bridgePart||o.person).map(o=>o.id));canvas.dataset.frameLoop=JSON.stringify(cityFrameLoop.report());canvas.dataset.cutaway=JSON.stringify({policy:'structural-plus-local-bridge',imagePolicy:'actor-local-image-structures',eligible:list.filter(cityCutawayEligible).length,excluded:list.filter(o=>!cityCutawayEligible(o)).length,limit:2,opacity:.82,bridgeLocalTransmission:BRIDGE_LOCAL_CUTAWAY_TRANSMISSION,localImageObjects:bridgeCutawayMasks.size,windowWidth:44,windowHeightFactor:.96});canvas.dataset.legacyFit=JSON.stringify({id:'LEGACY-SCALE-1',active:sceneryObjects.filter(o=>o.legacyFitted).length,holds:sceneryObjects.filter(o=>o.legacyFitHold).length,doorHeight:65,bitmapCopies:0,newArtwork:false,uniqueReplacementComplete:false});canvas.dataset.watchRemainingHouses=JSON.stringify(watchRemainingHouses?.report()||null);canvas.dataset.watchCourtyardHouses=JSON.stringify(watchCourtyardHouses?.report()||null);canvas.dataset.watchFourthHouses=JSON.stringify(watchFourthHouses?.report()||null);canvas.dataset.watchIndividualHouses=JSON.stringify(watchIndividualHouses?.report()||null);canvas.dataset.watchFrontageExtension=JSON.stringify(watchFrontageExtension?.report()||null);canvas.dataset.watchNeighbourhood=JSON.stringify(watchNeighbourhood?.report()||null);canvas.dataset.cityLights=JSON.stringify(cityStreetLamps?.report()||null);canvas.dataset.lighting=JSON.stringify(windowLighting.report());canvas.dataset.frameCost=frameCost.toFixed(2);canvas.dataset.freeWalk=JSON.stringify({...freeWalk.report(),openGround:openGround.report(),nearbyOpenGround:openGround.nearby(player),view:{camera:cam,zoom,width:r.width,height:r.height}});canvas.dataset.graphics=JSON.stringify({mode:'sharp-baked-lighting',pixelRatio:r.pixelRatio,alphaCache:alphaCache.report(),frameCost});canvas.dataset.imageDensity=JSON.stringify(cityImageDensity.report());canvas.dataset.imageLoader=JSON.stringify(imageLoaderReport());canvas.dataset.ankhNorthHouses=JSON.stringify(ankhNorthHouses?.report()||null);canvas.dataset.docksideHouses=JSON.stringify(docksideHouses?.report()||null);canvas.dataset.housingLanes=JSON.stringify(atlasStreetSurface?.report()||null);canvas.dataset.paving=JSON.stringify({...pavingUnderlay.report(),approvedFinish:cityFootways.report(),paintedShoplane:paintedShoplane?.report()||null});canvas.dataset.operaSteps=JSON.stringify(operaPublicSteps.report());canvas.dataset.riverfront=JSON.stringify(e045Riverfront?.report()||{ready:false,originalGroundRetained:true});canvas.dataset.neighbourhoodStreets=JSON.stringify(neighbourhoodStreets?.report()||{ready:false,originalGroundRetained:true});canvas.dataset.e045Court=JSON.stringify(e045CourtSurface?.report()||{ready:false,originalGroundRetained:true});canvas.dataset.ground=JSON.stringify(ground.report());canvas.dataset.bridges=JSON.stringify(bridgePainter.report());canvas.dataset.bankContacts=JSON.stringify(bankPainter.report());canvas.dataset.quayWalls=JSON.stringify(quayWalls.report());canvas.dataset.groundCache=JSON.stringify(groundCache.report());canvas.dataset.quarterLots=String(quarter.lots.length+infill.lots.length);canvas.dataset.quarterBuffers=JSON.stringify({fallbackLots:quarterFallbacks.length,canvases:quarterCache.size,surfaceMiB:[...quarterCache.values()].reduce((n,b)=>n+b.im.width*b.im.height*4/1048576,0)});canvas.dataset.actorHeight=String(window.CWCharacters.height(characterPainter.playerMeta,characterPainter.playerKey));canvas.dataset.characters=JSON.stringify(characterPainter.report());canvas.dataset.shadesStreets=JSON.stringify(shadesStreets?.report()||{ready:false});canvas.dataset.universityStreets=JSON.stringify(universityStreets?.report()||{ready:false});canvas.dataset.doorHeights=quarter.doorHeightRange.join(',');if(conceptGround)canvas.dataset.conceptGround=JSON.stringify(conceptGround.report());if(shadesGround)canvas.dataset.shadesGround=JSON.stringify(shadesGround.report());}
 if(canvas.dataset.ready!=='true')startupMark('ready');
canvas.dataset.ready='true';if(!paused)startCartTraffic();streetLifeWarmup.afterDraw(now);profile?.mark('diagnostics');profile?.record(now,performance.now()-t);
}
const mapPointer=bindMapPointer({canvas,host:window,document,blocked:blockedModal,getView:()=>({x:cam.x,y:cam.y,zoom}),onEngage:()=>{if(stopMapTravel())tell('Walk stopped. You are in control.');window.CWP21Game?.cancelPursuitTracking?.();follow=true;},onDragStart:engageManual,onDrag:driveViewDrag,onDragEnd:stopManualMovement,onTap:(point,view)=>{const entrance=entranceHit(visibleEntranceDoors,point,project,view.zoom,canEnterDoor);if(entrance){tapRoute(entrance.position,entrance.edge,{arrivalMessage:'Walking to '+entrance.name+'. Use Enter at the doorway.'});return;}const p=unproject(point);if(!window.CWP21Game?.dimwellRunnerClick?.(p)&&!window.CWP21Game?.purseContactClick?.(p)&&!window.CWP21Game?.bridgeContactClick?.(p)&&!window.CWP21Game?.incidentContactClick?.(p)&&!window.CWP21Game?.marketContactClick?.(p)&&!window.CWP21Game?.sellerClick?.(p))tapRoute(p,undefined,{tapPoint:point,tapZoom:view.zoom});}});
// STRIDE circular controller: screen-aligned drag, eight-direction input with guarded source-edge diagonals.
const cityJoystick=window.CWJoystick.mount({element:document.querySelector('.city-dpad'),buttons:[...document.querySelectorAll('[data-city-step]')],host:window,document,step,stepMS:WALK_STEP_MS,keyboardSpace:'screen',startZone:CWLocomotion.profile.startZone,stopZone:CWLocomotion.profile.stopZone,driveByFrame:true,onDrive:(vector,now,input)=>{if(input)freeWalk.drive(vector,now);else freeWalk.advance(now,vector);updateManualHUD();},blocked:()=>document.hidden||blockedModal(),onEngage:engageManual,onStop:stopManualMovement});
window.CW_MOVEMENT_JOYSTICK=cityJoystick;
function stopMapTravel({keepTracking=false}={}){const hadRoute=route.length>0||!!tapPlanner?.pending();tapPlanner?.cancel();tapRouteGoal=null;tapRouteMeta=null;if(!keepTracking)window.CWP21Game?.cancelPursuitTracking?.();route=[];routeNotice=false;arrival=null;cityJoystick.stop();streetStepper.reset();if(hadRoute)update();return hadRoute;}
for(const event of ['blur','pagehide'])addEventListener(event,()=>{checkpointStreet(performance.now(),true);stopMapTravel();mapPointer.cancel();update();});
document.addEventListener('visibilitychange',()=>{if(document.hidden){checkpointStreet(performance.now(),true);stopMapTravel();mapPointer.cancel();update();}});
addEventListener('cw:p20-modal',e=>{if(e.detail?.open){stopMapTravel();mapPointer.cancel();update();}});
document.addEventListener('keydown',e=>{if(blockedModal()||e.defaultPrevented||e.ctrlKey||e.metaKey||e.altKey||e.target.closest('textarea,input,select,[contenteditable]:not([contenteditable="false"])'))return;if(e.key===' '&&!e.target.closest('button,a,[role="button"]')){e.preventDefault();cityJoystick.stop();$('city-use').click();}});
$('city-campus').onclick=()=>{camera('campus');tell('Unseen University — Tower of Art, Library, Great Hall and High Energy Magic. The Great Gates remain closed.');};
$('city-watch-neighbourhood').onclick=()=>{camera('watch-neighbourhood');tell('Watch neighbourhood · '+[watchNeighbourhood,watchFrontageExtension,watchIndividualHouses,watchFourthHouses,watchCourtyardHouses,watchRemainingHouses].filter(Boolean).reduce((n,g)=>n+g.report().uniquePremises,0)+' unique premises and square lamps. Existing routes and doors retained.');};
$('city-streets').onclick=()=>{$('city-streets').dataset.view='core';camera('streets');tell('University neighbourhood. Choose the University in the atlas to walk the existing streets.');};
$('city-north-streets')?.addEventListener('click',()=>{$('city-streets').dataset.view='north003';camera('streets');tell('University north street. Existing public approaches and patrol routes are retained.');});
$('city-east-streets')?.addEventListener('click',()=>{$('city-streets').dataset.view='shoplane004';camera('streets');tell('University east courts. Existing public approaches and private yards retained.');});
$('city-south-courts')?.addEventListener('click',()=>{$('city-streets').dataset.view='south005';camera('streets');tell('University south courts. Existing streets and private households retained.');});
$('city-lower-lane')?.addEventListener('click',()=>{$('city-streets').dataset.view='lower006';camera('streets');tell('University lower lane. Existing approaches and private yards retained.');});
$('city-west-shoplane')?.addEventListener('click',()=>{$('city-streets').dataset.view='west010';camera('streets');tell('University west shop lane. Private shop-homes, workshops and public approaches.');});
$('city-south-yards')?.addEventListener('click',()=>{$('city-streets').dataset.view='south009';camera('streets');tell('University southern yards. Existing private households, service courts and public approaches retained.');});
$('city-craft-courts')?.addEventListener('click',()=>{$('city-streets').dataset.view='craft008';camera('streets');tell('University craft courts. Existing private households, working courts and public approaches retained.');});
$('city-east-yard')?.addEventListener('click',()=>{$('city-streets').dataset.view='east007';camera('streets');tell('University east yards. Existing private households, working courts and public approaches retained.');});
$('city-dimwell').onclick=()=>{camera('dimwell');tell('Dimwell · the cobbler’s workshop, private working yard and the four unique E043 premises. Choose Dimwell cobbler in the map to walk to its threshold.');};
$('city-shades').onclick=()=>{camera('shades');tell('The Shades · joined homes, shops and working courts. Use the city atlas to walk to the Shades Tenement.');};
$('city-follow').onclick=()=>{follow=true;inspectedBridge=null;zoom=DEFAULT_CITY_ZOOM;update();};$('city-square').onclick=()=>camera('front');$('city-whole').onclick=()=>camera();$('city-cutaway').onclick=()=>{fade=!fade;$('city-cutaway').textContent='Cutaway '+(fade?'ON':'OFF');$('city-cutaway').setAttribute('aria-pressed',String(fade));};$('city-save').onclick=save;$('city-appearance').onclick=()=>characterPainter.openStudio().catch(e=>tell('Appearance could not open: '+e.message));$('city-sound').onclick=()=>{sound=!sound;window.CWTeamAudio.setEnabled(sound);$('city-sound').textContent='Sound '+(sound?'ON':'OFF');$('city-sound').setAttribute('aria-pressed',String(sound));};
// Door placement is complete before this point. The index contains positions
// only; current entrance eligibility is still resolved on each visible draw.
const doorMarkerIndex=createDoorMarkerIndex(world.doors,project);
nearbyDoorIndex=doorMarkerIndex;nearbyDoorCount=world.doors.size;
const select=$('city-destination');
function refreshAtlasDoorLabels(){
 for(const option of select.options){const door=world.doors.get(option.value);if(!door)continue;
  const label=door.name+' · '+entranceLabel(door,canEnterDoor);if(option.textContent!==label)option.textContent=label;
 }
}
for(const d of world.doors.values()){const o=document.createElement('option');o.value=d.game_id;o.textContent=d.lf_id+' · '+d.name+(d.held?' · CLOSED':'');select.appendChild(o);}
for(const b of allBridges.bridges){const o=document.createElement('option');o.value='crossing:'+b.edge;o.textContent=data.relations.find(e=>e.edge_id===b.edge).name+' · painted crossing';select.appendChild(o);}
if(e045Premise002){const o=document.createElement('option');o.value=e045Premise002.gameId;o.textContent='E045 · russet house approach';select.append(o);}
if(e045Premise){const o=document.createElement('option');o.value=e045Premise.gameId;o.textContent='E045 · stone house approach';select.append(o);}
if(e045WestState){const o=document.createElement('option');o.value='scenic:e045-ochre-house';o.textContent='E045 · ochre house exterior';select.append(o);}
if(dimwellWorkshop){const o=document.createElement('option');o.value=dimwellWorkshop.gameId;o.textContent='Dimwell · cobbler workshop';select.append(o);}
// Existing public joins only: atlas waypoints do not register a door or change the graph.
const e045Waypoints=new Map();if(e045Riverfront){const d=e045Riverfront.waypoint;e045Waypoints.set(d.game_id,d);const o=document.createElement('option');o.value=d.game_id;o.textContent=d.name;select.append(o);}
for(const [game_id,name,position,join] of [
 ['waypoint:e045-misbegot','E045 · Misbegot Bridge landing',[34,197],'E007'],
 ['waypoint:e045-treacle','E045 · Treacle Mine Road junction',[52,225],'E046']
]){
 const membership=world.members.get(position.join(','));
 if(!membership?.has('E045')||!membership.has(join))continue;
 e045Waypoints.set(game_id,{game_id,name,position,edge:'E045',held:false,waypoint:true});
 const o=document.createElement('option');o.value=game_id;o.textContent=name;select.append(o);
}
// The hosted court walk verified this exact public approach. Only expose it
// when the installed court and its existing route still admit the point.
const e045CourtPoint=[46,203];
if(e045CourtSurface&&world.members.get(key(e045CourtPoint))?.has('E045')&&openGround.clearPoint(e045CourtPoint)&&streetTapCellConnected(world,e045CourtPoint)){
 const game_id='waypoint:e045-court',name='Riverside court';
 e045Waypoints.set(game_id,{game_id,name,position:e045CourtPoint,edge:'E045',held:false,waypoint:true,overviewPin:true});
 const o=document.createElement('option');o.value=game_id;o.textContent=name;select.append(o);
}
function selected(id=select.value){if(id==='scenic:e045-ochre-house'&&e045WestState)return {game_id:id,name:'Unnamed E045 ochre house',position:[35,216],edge:'E045',held:false,case_function_preserved:'Original unnamed house: a public exterior approach, with no new interior.'};if(e045Waypoints.has(id))return e045Waypoints.get(id);if(id===e045Premise002?.gameId)return {game_id:e045Premise002.gameId,name:e045Premise002.name,position:e045Premise002.landing,edge:e045Premise002.edge,held:false,case_function_preserved:"Existing E045 public approach; original unnamed house, no new interior."};if(id===e045Premise?.gameId)return {game_id:e045Premise.gameId,name:e045Premise.name,position:e045Premise.landing,edge:e045Premise.edge,held:false,case_function_preserved:"Existing public E045 approach; unnamed original infill, no new interior."};if(id===dimwellWorkshop?.gameId)return {game_id:dimwellWorkshop.gameId,name:dimwellWorkshop.name,position:dimwellWorkshop.landing,edge:dimwellWorkshop.edge,held:false,case_function_preserved:'An unnamed working cobbler and upstairs home, with a private leather-working yard.'};if(!id.startsWith('crossing:'))return world.doors.get(id);const edge=id.split(':')[1],b=allBridges.bridges.find(b=>b.edge===edge);return {game_id:id,name:data.relations.find(e=>e.edge_id===edge).name,position:[b.anchor[0],Math.round(b.anchor[1]+b.length/2)],edge,held:false,case_function_preserved:'The existing measured crossing. Approved painted crossing.'};}function detail(){const d=selected();$('destination-detail').textContent=d.name+' · '+(d.waypoint?'Public junction':entranceLabel(d,canEnterDoor)+' · '+(d.held?d.reason:'Walkable approach'))+'. '+(d.game_id==='university'&&canEnterDoor(d)?'Enter the University to explore its rooms and stairs.':d.case_function_preserved||'')+(d.game_id==='temple'?' Its original plot is not canon verified.':'');$('city-visit').disabled=d.held;}
// Show the real Short junction rather than offering a crossing where the
// Shades road bands overlap without sharing an authored endpoint.
const shortNode=world.nodes.get('short');
if(shortNode){
 const [x,y]=shortNode.map(Math.round),points=[];
 for(let dx=-1;dx<=1;dx++)for(let dy=-1;dy<=1;dy++)points.push([x+dx,y+dy]);
 points.sort((a,b)=>distance(a,shortNode)-distance(b,shortNode));
 const position=points.find(p=>world.members.get(key(p))?.has('E053')&&world.neighbours([...p,'E053']).some(q=>q[2]==='E058')&&openGround.clearPoint(p));
 if(position){
  const game_id='waypoint:short-junction',name='Short street junction';
  e045Waypoints.set(game_id,{game_id,name,position,edge:'E053',held:false,waypoint:true});
  const o=document.createElement('option');o.value=game_id;o.textContent=name;select.append(o);
 }
}
function addAtlasWaypoints(list){for(const waypoint of list){if(e045Waypoints.has(waypoint.game_id))continue;e045Waypoints.set(waypoint.game_id,waypoint);const o=document.createElement('option');o.value=waypoint.game_id;o.textContent=waypoint.name;select.append(o);}}
addAtlasWaypoints(atlasStreetPlan?.waypoints||[]);
const refreshDwarfCulture=mountDwarfMapCulture($('destination-detail').parentElement,()=>select.value);select.addEventListener('change',refreshDwarfCulture);
// Isolated fill behind the dock workshop and in the Shades is not a walking
// destination. Keep old save anchors intact; show the paving again if a legal
// step is restored by a later street change.
function atlasWalkableExclusions(){
 return new Set([[33,248],[84,264]].filter(p=>!streetTapCellConnected(world,p)).map(key));
}
const cityAtlas=bindCityAtlas($('atlas-dialog'),{getGuide:()=>cityGuide?.route()||null,getPlayer:()=>freeWalk.foot()||player,getBeatStop:()=>window.CWP21Game?.patrolDuty?.mapStop(),getDestinations:()=>[...select.options].map(o=>selected(o.value)),getSelected:selected,getNetwork:()=>world,getWalkableExclusions:atlasWalkableExclusions,getStreetLanes:()=>atlasStreetPlan?.strips||[],getCourses:()=>neighbourhoodStreets?.finish||[],getParcels:()=>sceneryObjects.filter(o=>o.rect&&!o.person&&!o.bridgePart&&!['street-lamp','ground-contact','street-furniture'].includes(o.sceneryKind)&&o.collisionMode!=='explicit-park-prop').map(o=>o.rect),getRoute:d=>streetPath(world,player,d.position,d.edge,{occupied:streetOccupied})});
// Lantern trail and edge arrow to the current assignment (?guide=0 turns it off).
cityGuide=createCityGuide({world,streetPath,project,getPlayer:()=>freeWalk.foot()||player,getTarget:()=>window.CWP21Game?.guideTarget?.()||null,canvas,enabled:!/[?&]guide=0(&|$)/.test(location.search)});window.CWCityGuide=cityGuide;
select.onchange=detail;detail();$('atlas-open').onclick=()=>{stopMapTravel();refreshAtlasDoorLabels();detail();$('atlas-dialog').showModal();cityAtlas.open();};$('atlas-close').onclick=()=>$('atlas-dialog').close();$('city-visit').onclick=()=>{const d=selected();$('atlas-dialog').close();nav(d.position,d.edge);};$('city-home').onclick=()=>{$('atlas-dialog').close();nav([126,132],'RC1');};$('city-look').hidden=true;$('city-look').onclick=()=>{const d=selected();$('atlas-dialog').close();camera();tell('The view follows your patrol. Choose Walk there to visit '+d.name+'.');};
let universityView=null;
// Map/View/Examine restore their opener by default; return steering to the city.
for(const id of ['atlas-dialog','cw-phone-camera','place-dialog']){const dialog=$(id);if(!dialog)continue;new MutationObserver(()=>{if(!dialog.open&&!blockedModal())canvas.focus({preventScroll:true});}).observe(dialog,{attributes:true,attributeFilter:['open']});}

async function openUniversity(){stopMapTravel();if(window.CWP21Game?.enterUniversity)return window.CWP21Game.enterUniversity();route=[];if(!universityView)universityView=await createUniversityView({dialog:$('university-dialog'),canvas:$('university-scene'),load,read,recruit,characterPainter,close:()=>{tell('Returned to the same University approach.');update();canvas.focus();}});universityView.open();}
let roomLoadTimer;
function openRoom(d){
 stopMapTravel();
 if(window.CWP21Game){window.CWP21Game.room(d);return;}
 route=[];roomPending=true;
 const dialog=$('room-dialog'),frame=$('room-frame');
 dialog.dataset.loading='';$('room-title').textContent=d.name;$('room-loading').hidden=false;
 $('room-return').textContent='Cancel';frame.inert=true;
 frame.src='campaign-engine.html?rebuild-room='+encodeURIComponent(d.legacy_binding.legacy_interior_key);
 dialog.showModal();window.CWTeamAudio.cue('door-open');
 roomLoadTimer=setTimeout(()=>{roomReturn();tell('The interior could not load. Try the entrance again.');},25000);
}
$('city-use').onclick=()=>{if(blockedModal())return;const duty=window.CWP21Game?.patrolDuty,active=duty?.view();if((active?.dimwell||active?.delivery)&&active.action==='inspect'){duty.inspect();return;}if(duty?.handleDimwellFollowup())return;if(['post-office','royal-bank'].includes(nearDoor()?.game_id)){window.CWP21Game?.room(nearDoor());return;}if(nearDoor()?.shop_key||nearDoor()?.lodging_grade!==undefined){window.CWP21Game?.interact();return;}if(dimwellWorkshop&&distance(player,dimwellWorkshop.landing)<1.2){$('place-title').textContent='Cobbler workshop · Dimwell';$('place-text').textContent='Boots and wooden lasts fill the display. A patched apron dries upstairs, and leather offcuts are gathered in the private working yard. An order slip tucked beside the door lists three pairs awaiting collection.';$('place-dialog').showModal();return;}if(window.CWP21Game?.interact())return;const d=nearDoor();if(d?.game_id==='university'){openUniversity().catch(e=>tell('University view could not open: '+e.message));return;}if(d?.legacy_binding?.legacy_interior_key){if(canEnterDoor(d))openRoom(d);else tell(d.game_id==='crypt'?'The crypt is sealed until you have a reason to enter.':d.name+' is closed for now.');return;}if(d){$('place-title').textContent=d.name;$('place-text').textContent=d.case_function_preserved;$('place-dialog').showModal();return;}if(player[2]==='E004'){nav([83,player[1]>180?164:196],'E004');return;}if(distance(player,npc)<=2){$('place-title').textContent='Sergeant Colon';$('place-text').textContent='The patrol passes through the square and along the shared street. Your assignment and patrol now share one campaign record.';$('place-dialog').showModal();return;}nav([126,132],'RC1');};
function roomReturn(){if(!$('room-dialog').open)return;const w=$('room-frame').contentWindow;if(roomPending){clearTimeout(roomLoadTimer);$('room-dialog').close();$('room-frame').src='about:blank';roomPending=false;tell('Returned to the same measured approach.');return;}w?.postMessage({type:'cw-rebuild-return'},location.origin);}
$('room-return').onclick=roomReturn;$('room-dialog').addEventListener('cancel',e=>{e.preventDefault();roomReturn();});window.addEventListener('message',e=>{if(e.origin!==location.origin||e.source!==$('room-frame').contentWindow)return;if(e.data?.type==='cw-rebuild-room-ready'&&roomPending&&$('room-dialog').open){clearTimeout(roomLoadTimer);roomPending=false;$('room-loading').hidden=true;$('room-frame').inert=false;$('room-return').textContent='Return to city';delete $('room-dialog').dataset.loading;canvas.dataset.room=e.data.room;}if(e.data?.type==='cw-rebuild-room-exit'){$('room-dialog').close();$('room-frame').src='about:blank';canvas.dataset.room='city';window.CWTeamAudio.cue('door-close');tell('Returned to the same measured approach.');update();canvas.focus();}});$('place-close').onclick=()=>$('place-dialog').close();
window.CWRebuiltCity=Object.freeze({report:()=>({mateStreet:mateStreetArt.report(),fortifications:cityFortifications.report(),landmarkExteriors:landmarkExteriors.report(),genericLandmarkStandIns:sceneryObjects.filter(o=>o.id.startsWith('landmark:')&&o.sourceAsset?.startsWith('legacy:')).map(o=>o.landmark?.game_id),palace:palacePrecinct.report(),phoneBudget:phoneBudget.report(),imageDensity:cityImageDensity.report(),watchRemainingHouses:watchRemainingHouses?.report()||null,cityStreetLamps:cityStreetLamps?.report()||null,watchCourtyardHouses:watchCourtyardHouses?.report()||null,watchFourthHouses:watchFourthHouses?.report()||null,watchIndividualHouses:watchIndividualHouses?.report()||null,watchFrontageExtension:watchFrontageExtension?.report()||null,watchNeighbourhood:watchNeighbourhood?.report()||null,wharfinger:wharfingerStreets?.report()||null,wharfingerExtension:wharfingerExtension?.report()||null,wharfingerEast:wharfingerEast?.report(),wharfingerWest:wharfingerWest?.report()||null,wharfingerRear:wharfingerRear?.report()||null,wharfingerRange:wharfingerRange?.report()||null,build:window.CW_LAB_RELEASE.buildId,lighting:windowLighting.report(),position:player.slice(),npc:npc.slice(),walkCells:world.members.size,localCells:world.rc1.size,steps,blocked,routeLength:route.length,visited:[...visits],faded,minimumTransmission,frameCost,groundCache:groundCache.report(),landmarks:world.doors.size,openApproaches:[...world.doors.values()].filter(d=>!d.held).length,held:[...world.doors.values()].filter(d=>d.held).map(d=>d.lf_id),characters:characterPainter.report(),universityStreets:universityStreets?.report()||null,universityCampus:universityCampus.report(),shadesStreets:shadesStreets?.report()||null,dimwellWorkshop:dimwellWorkshop?.report()||null,e043Premise:e043Premise?.report()||null,e043Premise002:e043Premise002?.report()||null,e043Premise003:e043Premise003?.report()||null,e043Premise004:e043Premise004?.report()||null,shadesGround:shadesGround?.report()||null,river:riverPainter.report(),quayWalls:quayWalls.report(),paving:{publicCorrection:publicPaving.report(),...pavingUnderlay.report(),approvedFinish:cityFootways.report(),paintedShoplane:paintedShoplane?.report()||null},ground:ground.report(),quarter:{id:quarter.id,lots:quarter.lots.length+infill.lots.length,adjoiningLots:infill.lots.length,partyWallUnits:quarter.partyWallUnits+infill.partyWallUnits,doorHeightRange:quarter.doorHeightRange,actorHeight:60,paintCache:quarterCache.size,legacyFallbackLots:quarterFallbacks.length},bridges:bridgePainter.report(),bankContacts:bankPainter.report(),bridgeArt:{id:pons.asset_id,anchor:PONS.anchor,geometryUnchanged:true,waterCentrelineInterval:bridgeWaterSpan(world.water),masonryClippedPixels},university:universityView?.report()||null,sourceImplementationFlags:data.relations.filter(e=>e.implementation_authorized).length,saveKey:window.CWP21State.KEY,roomSaveNamespace:window.CWP21State.KEY,originalForecourts:world.forecourts.length,operaRegistration:opera.registration}),routeTo:(id)=>{const d=id==='crossing:E004'?{position:[83,180],edge:'E004'}:world.doors.get(id);return d&&!d.held?streetPath(world,player,d.position,d.edge,{occupied:streetOccupied}):null;}});
const bridgePicker=$('city-bridge-picker');
for(const b of allBridges.bridges){const destination=world.doors.get('crossing:'+b.edge),o=document.createElement('option');o.value=b.edge;o.textContent=data.relations.find(e=>e.edge_id===b.edge)?.name||b.edge;bridgePicker.append(o);}
bridgePicker.onchange=()=>{if(!bridgePicker.value)return;select.value='crossing:'+bridgePicker.value;detail();$('city-look').onclick();};
canvas.dataset.dimwell=JSON.stringify(dimwellWorkshop?.report()||{ready:false});
canvas.dataset.e043Premise=JSON.stringify(e043Premise?.report()||{ready:false});
canvas.dataset.e043Premise002=JSON.stringify(e043Premise002?.report()||{ready:false});
canvas.dataset.e043Premise003=JSON.stringify(e043Premise003?.report()||{ready:false});
canvas.dataset.e045Premise002=JSON.stringify(e045Premise002?.report()||{ready:false});
canvas.dataset.e045Premise=JSON.stringify(e045Premise?.report()||{ready:false});
canvas.dataset.e043Premise004=JSON.stringify(e043Premise004?.report()||{ready:false});
canvas.dataset.landmarkExteriors=JSON.stringify(landmarkExteriors.report());canvas.dataset.genericLandmarkStandIns=JSON.stringify(sceneryObjects.filter(o=>o.id.startsWith('landmark:')&&o.sourceAsset?.startsWith('legacy:')).map(o=>o.landmark?.game_id));canvas.dataset.river=JSON.stringify(riverPainter.report());canvas.dataset.waterCollision=JSON.stringify(waterCollision.report());canvas.dataset.ankhNorthHouses=JSON.stringify(ankhNorthHouses?.report()||null);canvas.dataset.docksideHouses=JSON.stringify(docksideHouses?.report()||null);canvas.dataset.housingLanes=JSON.stringify(atlasStreetSurface?.report()||null);canvas.dataset.paving=JSON.stringify({...pavingUnderlay.report(),approvedFinish:cityFootways.report(),paintedShoplane:paintedShoplane?.report()||null});ready=true;(function startWhenPlayable(){if(document.body.dataset.cityBoot==='ready')setTimeout(()=>startRiverDetail().then(()=>LOW_MEMORY?undefined:startPublicPaving()).then(startAtlasStreets),1000);else if(document.body.dataset.cityBoot!=='failed')setTimeout(startWhenPlayable,400);})();new ResizeObserver(size).observe(canvas);addEventListener('resize',size);size();if(!follow)camera('front');update();tell(saveError||'Report to Sergeant Colon, or follow your assignment through the seven-bridge city.');const query=new URL(location.href).searchParams,inspect=query.get('inspect'),place=query.get('place');if(allBridges.bridges.some(b=>b.edge===inspect)){bridgePicker.value=inspect;select.value='crossing:'+inspect;detail();$('city-look').onclick();}else if(place&&world.doors.has(place)){select.value=place;detail();$('city-look').onclick();}if(query.get('area')==='dimwell')camera('dimwell');if(query.get('area')==='shades')camera('shades');if(query.has('campus'))camera('campus');if(follow){const p=project(player);cam={x:p.x,y:p.y-90};}window.CWPhoneBoot?.stage('Loading paintings near your patrol');await cityImageDensity.prefetch(sceneryObjects.filter(o=>visibleNear(o.bounds,canvasSize,160)),{required:true});canvas.dataset.imageDensity=JSON.stringify(cityImageDensity.report());canvas.dataset.imageLoader=JSON.stringify(imageLoaderReport());startupMark('draw-start');
window.CWPhoneBoot?.stage('Drawing your patrol');
const cityFrameLoop=createCityFrameLoop({paint:frame,fail:error=>window.CWPhoneBoot?.fail(error)});
window.CWCityFrameStatus=cityFrameLoop.report;
addEventListener('pagehide',()=>cityFrameLoop.stop());

window.CW_PATROL_DESCRIPTION=()=>({location:$('city-location').textContent,position:'Position '+player[0]+', '+player[1],objective:'Objective: '+($('p21-objective')?.textContent||$('city-use').textContent),stats:$('city-progress').textContent,nearby:[...(distance(player,npc)<=8?['Sergeant Colon at '+npc.slice(0,2).join(', ')]:[]),...(dimwellWorkshop&&distance(player,dimwellWorkshop.landing)<=10?[dimwellWorkshop.name+' at '+dimwellWorkshop.landing.slice(0,2).join(', ')]:[]),...[...world.doors.values()].filter(d=>distance(player,d.position)<=10).map(d=>d.name+' '+entranceLabel(d,canEnterDoor)+' at '+d.position.slice(0,2).join(', '))],moves:[['Up-right',0,-1],['Up-left',-1,0],['Down-left',0,1],['Down-right',1,0]].map(([n,x,y])=>n+': '+(world.neighbours(player).some(q=>q[0]===player[0]+x&&q[1]===player[1]+y&&key(q.slice(0,2))!==key(npc.slice(0,2)))?'open':'blocked')).join('; '),actions:[{id:'city-use',label:$('city-use').textContent},{id:'atlas-open',label:'City atlas'},{id:'city-save',label:'Save patrol'}]});

// Exact recruit coordinates and existing registered fountain; review camera is not a listener.
window.CW_AUDIO_CONTEXT=()=>({sceneKey:'rebuilt-city',inside:false,room:null,position:player.slice(0,2),weather:'none',
 fountainGain:Math.max(0,1-Math.hypot(player[0]-128.5,player[1]-137.5)/7),hearthGain:0,
 waterGain:allBridges.bridges.some(b=>b.edge===player[2])?0.65:0,woodenInterior:false});

window.CWP21City={movementProfile:{reference:CWLocomotion.profile.reference,stepMS:WALK_STEP_MS,timeScale:160/WALK_STEP_MS},refreshClock:()=>{clockSlot=-1;},clock:()=>({...cityClock}),worldServices,world,data,allBridges,characterPainter,nav,serviceRoute,tell,save,update,position:()=>player.slice(),footPosition:()=>freeWalk.foot(),steps:()=>steps,visits:()=>[...visits],stop:()=>{window.CWP21Game?.cancelPursuitTracking?.();stopMapTravel();mapPointer.cancel();},restore:p=>{if(validSave({version:7,position:p,visited:[]},world)){stopMapTravel();mapPointer.cancel();freeWalk.clear();player=p.slice();follow=true;update();}},isNavigating:()=>route.length>0||!!tapPlanner?.pending(),nearDoor,nearColon:()=>distance(player,npc)<=3};
startupMark('assignment-start');
window.CWPhoneBoot?.stage('Preparing your Watch assignment');
npc=[121,135,'RC1'];npcRoute=[];await import('./cw-p21-game.mjs?v=rooms-complete-1-guide-b33-resume2-news1-hud1-mix1-sheet12-trail0-d28-gpu1-bmp2-indoor1-tx1-paint1-style2-lite1-sharp1-point2');refreshAtlasDoorLabels();
if(e043QuayRecovery||mateStreetRecovery||recoveredRiverPosition||palaceBRecovery||e045WorkshopRecovery||e045PairRecovery||e046P03Recovery||e046P04P05Recovery||e046P06Recovery||hideParkRecovery){try{const currentCampaign=window.CWP21State.create(localStorage);currentCampaign.navigation(player,[...visits],steps,freeWalk.foot());currentCampaign.project();}catch{}tell(e043QuayRecovery?'Your saved patrol is on clear ground beside the quay lodging house. Your progress and equipment are kept.':mateStreetRecovery?'Your saved patrol is on clear ground beside the joined premises. Your case progress and equipment are kept.':hideParkRecovery?'Your saved patrol is on clear ground beside the new premises. Your case progress and equipment are kept.':e046P06Recovery?'Your saved patrol has moved to clear public ground beside the new dockside workshop. Your case progress and equipment are kept.':e046P04P05Recovery?'Your saved patrol has moved to clear public ground beside the new E046 premises. Your case progress and equipment are kept.':e046P03Recovery?'Your saved patrol has moved to clear public ground beside the western E046 premises. Your case progress and equipment are kept.':e045PairRecovery?'Your saved patrol has moved to clear public ground beside the joined premises.':e045WorkshopRecovery?'Your saved patrol has moved to safe ground on the same street beside the new workshop. Your case progress and equipment are kept.':palaceBRecovery?'Your saved patrol position is no longer available. You have been moved to the nearest safe point on the same street. Your case progress and equipment are kept.':'Your patrol is back on safe ground. Your case progress and equipment are kept.');}
addEventListener('pageshow',()=>cityFrameLoop.start());
if(LOW_MEMORY){
 window.CWPhoneBoot?.stage('Painting the streets around you');
 // Match the walking camera, including a saved continuous foot position.
 const p=project(freeWalk.foot()||player),cx=p.x,cy=p.y-45;
 const {width,height}=canvasSize;
 const bounds=[cx-width/(2*zoom),cy-height/(2*zoom),cx+width/(2*zoom),cy+height/(2*zoom)];
 await cityImageDensity.prefetch(sceneryPaintings(bounds,24),{required:true});
}
window.CWPhoneBoot?.stage('Drawing your patrol');
cityFrameLoop.start();

$('city-wharfinger').onclick=()=>camera('wharfinger');

canvas.dataset.parcel590=JSON.stringify(parcel590?.report()||{ready:false});

canvas.dataset.parcel562=JSON.stringify(parcel562?.report()||{ready:false});

canvas.dataset.parcel582=JSON.stringify(parcel582?.report()||{ready:false});

canvas.dataset.parcel583=JSON.stringify(parcel583?.report()||{ready:false});

canvas.dataset.parcel591=JSON.stringify(parcel591?.report()||{ready:false});

canvas.dataset.parcel613=JSON.stringify(parcel613?.report()||{ready:false});

canvas.dataset.parcel568=JSON.stringify(parcel568?.report()||{ready:false});

canvas.dataset.parcel569=JSON.stringify(parcel569?.report()||{ready:false});

canvas.dataset.parcel570=JSON.stringify(parcel570?.report()||{ready:false});
