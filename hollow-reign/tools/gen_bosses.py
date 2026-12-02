#!/usr/bin/env python3
"""Authoring script for data/bosses.json (the JSON is what the game loads)."""
import json, os
def A(dir, windup, dmg, **k):
    d = dict(dir=dir, windup=windup, dmg=dmg, swing=0.30, guard=round(dmg*1.3), parry=True, unblockable=False, element=None, kind="slash")
    d["dodge"] = "L" if "L" in dir else "R" if "R" in dir else "any"
    d.update(k); return d
def C(id, w, attacks, recover=1.2, tags=("basic",), range="near", retreat=False, gap=0.15):
    return dict(id=id, w=w, attacks=attacks, recover=recover, tags=list(tags), range=range, retreat=retreat, gap=gap)
B = []
# ---------------------------------------------------------------- lesser foes
# Four archetypes, re-skinned and re-tuned per region, so the road to each
# guardian teaches the things that guardian will test.
def _base(id, name, region, hp, rig, combos, punish, speed, xp, gold, patience=3, adapt=0.4, posture=60, idle=(0.9,1.6), weak=None, cls="Humanoid"):
    return dict(id=id, name=name, title="", cls=cls, region=region, boss=False, hp=hp, armor=0.0, posture=posture, patience=patience, adapt=adapt,
        idle=list(idle), weak=weak, xp=xp, gold=gold, loot=[], rig=rig, music="combat_a", punish=punish,
        phases=[dict(at=1.0, speed=speed, combos=combos)])
def soldier(id, name, region, hp, dmg, rig, speed=1.0, el=None, xp=60, gold=40):
    return _base(id, name, region, hp, rig, [
        C("cut_l",3,[A("L",0.85,dmg,element=el)],1.3),
        C("cut_r",3,[A("R",0.85,dmg,element=el)],1.3),
        C("chop",2,[A("D",1.0,round(dmg*1.3),element=el)],1.5),
        C("one_two",2,[A("L",0.8,dmg),A("R",0.6,dmg)],1.5,tags=("anti_dodge",)),
        C("shove",1,[A("U",0.9,round(dmg*0.8),guard=dmg*3,kind="thrust")],1.2,tags=("anti_block",)),
    ], A("D",0.5,dmg,swing=0.25), speed, xp, gold)
def duelist(id, name, region, hp, dmg, rig, speed=1.0, el=None, xp=80, gold=55):
    # quick, light, never stands still: teaches rapid parries and the lunge
    d = round(dmg*0.75)
    return _base(id, name, region, round(hp*0.85), rig, [
        C("flick_l",2,[A("L",0.7,d,swing=0.22,element=el)],1.0),
        C("flick_r",2,[A("R",0.7,d,swing=0.22,element=el)],1.0),
        C("cross",3,[A("DL",0.7,d,swing=0.22),A("DR",0.5,d,swing=0.22)],1.2),
        C("three",3,[A("L",0.7,d,swing=0.22),A("R",0.5,d,swing=0.22),A("U",0.55,d,swing=0.22)],1.3,tags=("anti_dodge",)),
        C("skip_back",2,[A("R",0.65,d,swing=0.22)],0.45,retreat=True),
        C("lunge",3,[A("U",0.8,round(dmg*1.1),swing=0.2,kind="lunge")],1.2,range="far"),
    ], A("L",0.42,d,swing=0.2), speed, xp, gold, patience=2, adapt=0.6, posture=50, idle=(0.5,1.0), cls="Twin-Bladed" if rig.get("weapon") == "dual" else "Humanoid")
def brute(id, name, region, hp, dmg, rig, speed=1.0, el=None, xp=110, gold=75):
    # slow, heavy, breaks guards: teaches patience, dodging and delayed blows
    h = round(dmg*1.5)
    return _base(id, name, region, round(hp*1.5), rig, [
        C("haul_l",3,[A("L",1.2,h,element=el)],1.6),
        C("haul_r",3,[A("R",1.2,h,element=el)],1.6),
        C("held",3,[A("D",1.9,round(h*1.25),swing=0.26,kind="slam",element=el)],1.8,tags=("anti_parry",)),
        C("breaker",3,[A("D",1.25,dmg,guard=dmg*4,kind="slam")],1.5,tags=("anti_block",)),
        C("quake",2,[A("D",1.5,round(h*1.2),unblockable=True,parry=False,dodge="any",kind="slam")],1.9,tags=("anti_block","anti_parry")),
    ], A("U",0.55,dmg,swing=0.26,kind="thrust"), speed, xp, gold, posture=85, idle=(1.0,1.7), cls="Heavy")
def giant(id, name, region, hp, dmg, rig, speed=1.0, el=None, xp=200, gold=130):
    # towering: every blow is slow and enormous. Stomps cannot be blocked or parried; grabs must be sidestepped.
    h = round(dmg*1.8)
    return _base(id, name, region, round(hp*2.1), rig, [
        C("fell_l",3,[A("L",1.4,h,swing=0.36,kind="sweep",element=el)],1.9),
        C("fell_r",3,[A("R",1.4,h,swing=0.36,kind="sweep",element=el)],1.9),
        C("hammer",3,[A("D",1.7,round(h*1.2),swing=0.36,kind="slam",element=el)],2.1),
        C("hammer_held",2,[A("D",2.4,round(h*1.3),swing=0.28,kind="slam",element=el)],2.0,tags=("anti_parry",)),
        C("stomp",3,[A("D",1.3,round(h*0.9),unblockable=True,parry=False,dodge="any",kind="slam")],1.8,tags=("anti_block","anti_parry")),
        C("grab",2,[A("U",1.3,h,unblockable=True,parry=False,dodge="L",kind="thrust")],1.9,tags=("anti_block","anti_parry")),
        C("fell_fell",2,[A("L",1.35,h,swing=0.36,kind="sweep"),A("R",1.0,h,swing=0.36,kind="sweep")],2.2,tags=("anti_dodge",)),
    ], A("D",0.6,dmg,swing=0.28,kind="slam"), speed, xp, gold, patience=4, adapt=0.5, posture=120, idle=(1.1,1.9), cls="Giant")
def twin(id, name, region, hp, dmg, rig, speed=1.0, el=None, xp=120, gold=80):
    # two blades, never the same side twice: long alternating strings that demand direction changes
    d = round(dmg*0.7)
    f = lambda dir, w: A(dir, w, d, swing=0.2, element=el)
    return _base(id, name, region, round(hp*0.9), rig, [
        C("pair",3,[f("L",0.7),f("R",0.45)],1.1),
        C("cross",3,[f("DL",0.7),f("DR",0.45)],1.1),
        C("four",3,[f("L",0.68),f("R",0.45),f("DL",0.45),f("DR",0.45)],1.4,tags=("anti_dodge",)),
        C("five",2,[f("R",0.68),f("L",0.45),f("UR",0.45),f("UL",0.45),A("D",0.7,round(dmg*1.1),swing=0.22)],1.6,tags=("anti_dodge",)),
        C("stall",2,[f("L",0.65),A("R",1.3,dmg,swing=0.18)],1.2,tags=("anti_parry",)),
        C("whirl",2,[A("L",0.9,dmg,unblockable=True,dodge="L",parry=False,kind="sweep")],1.3,tags=("anti_block","anti_parry")),
        C("slip",2,[f("R",0.6)],0.4,retreat=True),
        C("dart",3,[A("U",0.75,dmg,swing=0.2,kind="lunge")],1.1,range="far"),
    ], A("R",0.4,d,swing=0.18), speed, xp, gold, patience=2, adapt=0.8, posture=50, idle=(0.45,0.9), cls="Twin-Bladed")
def double(id, name, region, hp, dmg, rig, speed=1.0, el=None, xp=140, gold=90):
    # a blade at each end of the haft: every cut is answered at once from the opposite side
    a = lambda dir, w, **k: A(dir, w, dmg, element=el, **k)
    return _base(id, name, region, round(hp*1.1), rig, [
        C("there_back",4,[a("L",0.9),a("R",0.5)],1.3),
        C("back_there",4,[a("R",0.9),a("L",0.5)],1.3),
        C("rise_fall",3,[a("U",0.9),a("D",0.5,kind="slam")],1.4),
        C("fall_rise",3,[a("D",0.95,kind="slam"),a("U",0.5)],1.4),
        C("mill",2,[a("DL",0.85),a("UR",0.5),a("DR",0.5),a("UL",0.5)],1.7,tags=("anti_dodge",)),
        C("butt",2,[A("U",0.9,round(dmg*0.7),guard=dmg*4,kind="thrust")],1.2,tags=("anti_block",)),
        C("held_spin",2,[a("L",1.8,swing=0.22),a("R",0.5)],1.4,tags=("anti_parry",)),
        C("vault_back",2,[a("U",0.7)],0.45,retreat=True),
        C("vault",3,[A("D",0.9,round(dmg*1.2),kind="lunge")],1.3,range="far"),
    ], A("L",0.45,dmg,swing=0.22), speed, xp, gold, patience=3, adapt=0.7, posture=70, idle=(0.7,1.3), cls="Double-Weapon")
def beast(id, name, region, hp, dmg, rig, speed=1.0, el=None, xp=150, gold=95):
    # not a soldier at all: it pounces, rakes and worries. Nothing it does is polite enough to block for long.
    return _base(id, name, region, round(hp*1.3), rig, [
        C("rake_l",3,[A("L",0.85,dmg,kind="sweep",element=el)],1.2),
        C("rake_r",3,[A("R",0.85,dmg,kind="sweep",element=el)],1.2),
        C("rakes",3,[A("L",0.85,dmg,kind="sweep"),A("R",0.55,dmg,kind="sweep"),A("L",0.55,dmg,kind="sweep")],1.5,tags=("anti_dodge",)),
        C("worry",3,[A("U",1.0,round(dmg*0.8),guard=dmg*3,kind="thrust"),A("U",0.6,round(dmg*0.8),guard=dmg*3,kind="thrust")],1.4,tags=("anti_block",)),
        C("crush",2,[A("D",1.4,round(dmg*1.6),unblockable=True,parry=False,dodge="any",kind="slam")],1.8,tags=("anti_block","anti_parry")),
        C("spring_back",3,[A("U",0.75,dmg,kind="sweep")],0.45,retreat=True),
        C("pounce",4,[A("D",0.95,round(dmg*1.3),kind="lunge",guard=dmg*3)],1.4,range="far"),
        C("feint_pounce",2,[A("D",1.8,round(dmg*1.4),swing=0.22,kind="lunge")],1.4,range="far",tags=("anti_parry",)),
    ], A("L",0.45,dmg,swing=0.22,kind="sweep"), speed, xp, gold, patience=2, adapt=0.7, posture=75, idle=(0.6,1.2), cls="Monstrosity")
def drake(id, name, region, hp, dmg, rig, speed=1.0, el="fire", xp=300, gold=190, weak="frost"):
    return _base(id, name, region, round(hp*1.4), rig, [
        C("snap_l",3,[A("L",0.9,dmg,kind="bite")],1.3),
        C("snap_r",3,[A("R",0.9,dmg,kind="bite")],1.3),
        C("lunge_bite",3,[A("U",1.0,round(dmg*1.2),kind="lunge")],1.4),
        C("claw",3,[A("DL",0.9,dmg,kind="sweep"),A("DR",0.7,dmg,kind="sweep")],1.5,tags=("anti_dodge",)),
        C("spit",3,[A("D",1.4,round(dmg*1.35),unblockable=True,parry=False,dodge="any",kind="breath",element=el)],1.7,tags=("anti_block","anti_parry")),
    ], A("U",0.5,dmg,swing=0.24,kind="bite"), speed, xp, gold, posture=80, weak=weak, cls="Monstrosity")
def eater(id, name, region, hp, dmg, rig, speed=1.0, xp=130, gold=90):
    # soul-eater: its grasp feeds it. Block and it still drinks; parry or dodge.
    return _base(id, name, region, hp, rig, [
        C("rake_l",3,[A("L",0.9,dmg,kind="sweep")],1.2),
        C("rake_r",3,[A("R",0.9,dmg,kind="sweep")],1.2),
        C("grasp",4,[A("U",1.15,round(dmg*0.9),drain=True,kind="thrust",guard=dmg*2)],1.4,tags=("anti_block",)),
        C("long_grasp",2,[A("U",2.0,dmg,drain=True,swing=0.24,kind="thrust",guard=dmg*2)],1.5,tags=("anti_parry","anti_block")),
        C("fade",2,[A("R",0.8,dmg,kind="sweep")],0.5,retreat=True),
        C("swoop",3,[A("D",0.95,round(dmg*1.1),drain=True,kind="lunge")],1.3,range="far"),
        C("rake_grasp",2,[A("L",0.85,dmg,kind="sweep"),A("U",0.8,dmg,drain=True,kind="thrust")],1.5,tags=("anti_dodge",)),
    ], A("U",0.5,dmg,drain=True,swing=0.24,kind="thrust"), speed, xp, gold, patience=2, adapt=0.8, posture=55, idle=(0.7,1.3), cls="Soul-Eater")
def R(metal, cloth, weapon, eye, helm, scale=1.0, **k):
    d = dict(scale=scale, metal=metal, cloth=cloth, weapon=weapon, eye=eye, helm=helm); d.update(k); return d
WR = dict(wraith=True, maw=True, cape=True)
B += [
 soldier("hollow_soldier","Hollow Soldier","courtyard",220,12,R("#7a7c80","#3a2a22","sword","#ffb060","kettle")),
 duelist("banneret","Banneret","courtyard",230,13,R("#8a8c90","#5a1616","sword","#ffb060","kettle",bulk=0.85,cape=True),xp=75,gold=50),
 brute("rampart_brute","Rampart Breaker","courtyard",240,13,R("#5c5a56","#2a1a14","axe","#ffb060","great",scale=1.22,bulk=1.4),xp=100,gold=70),

 soldier("blackwood_stalker","Blackwood Stalker","blackwood",300,16,R("#2e3a2c","#1c2418","axe","#b6ff7a","hood"),speed=1.1,xp=110,gold=70),
 duelist("thornblade","Thornblade","blackwood",310,17,R("#3a4434","#243018","dual","#b6ff7a","hood",bulk=0.82,cape=True),speed=1.05,xp=130,gold=85),
 brute("woodward","The Woodward","blackwood",320,17,R("#34302a","#1c1810","cleaver","#d8ff9a","hood",scale=1.28,bulk=1.5,antlers=True),speed=1.02,xp=160,gold=105),

 soldier("ash_acolyte","Ash Penitent","cathedral",380,21,R("#6a5a48","#5a1a14","sword","#ff7a3a","hood"),speed=1.12,el="fire",xp=170,gold=110),
 brute("censer_knight","Censer Knight","cathedral",400,22,R("#8c7a52","#4a1410","axe","#ff7a3a","great",scale=1.25,bulk=1.35,ember=True),speed=1.05,el="fire",xp=230,gold=150),
 eater("choir_wraith","Choir Wraith","cathedral",360,19,R("#3a3034","#1a1216","claws","#ffb0e0","hood",scale=1.1,bulk=0.8,**WR),xp=220,gold=140),

 brute("crypt_warden","Crypt Sentry","crypt",480,26,R("#48564e","#20282a","greatsword","#7affc8","great",scale=1.2,bulk=1.3),speed=1.08,xp=280,gold=180),
 duelist("drowned_squire","Drowned Squire","crypt",470,26,R("#5a6c66","#1c2a2c","sword","#7affc8","kettle",bulk=0.85),speed=1.1,xp=250,gold=160),
 eater("tomb_leech","Tomb Leech","crypt",460,24,R("#2a3432","#0e1614","claws","#7affc8","hood",scale=1.15,bulk=0.85,**WR),speed=1.05,xp=290,gold=185),

 soldier("scalebound","Scalebound Knight","roost",540,30,R("#7a4a34","#2a1410","axe","#ffa040","great",bulk=1.15,horns=True),speed=1.15,el="fire",xp=320,gold=200),
 duelist("ash_falconer","Ash Falconer","roost",540,30,R("#8a7460","#3a2418","dual","#ffa040","hood",bulk=0.82,cape=True),speed=1.15,el="fire",xp=340,gold=215),

 soldier("frost_thrall","Frost Thrall","citadel",600,33,R("#8aa6b4","#2a3a48","axe","#8fdcff","kettle"),speed=1.18,el="frost",xp=380,gold=235),
 duelist("rime_duelist","Rime Duelist","citadel",600,33,R("#a8c4d0","#243848","sword","#8fdcff","crown",bulk=0.85,cape=True,weapon_glow="#7fd4ff"),speed=1.18,el="frost",xp=400,gold=250),
 brute("glacier_brute","Glacier Hulk","citadel",620,34,R("#7a94a4","#1c2c3a","greatsword","#8fdcff","great",scale=1.3,bulk=1.45,frost=True),speed=1.1,el="frost",xp=460,gold=290),

 eater("soul_eater","Soul-Eater","deep",640,34,R("#2a2430","#120e18","claws","#c08aff","hood",scale=1.2,bulk=0.85,**WR),speed=1.12,xp=480,gold=300),
 duelist("husk","Emptied Husk","deep",660,36,R("#5a5660","#1a1620","sword","#c08aff","kettle",bulk=0.9),speed=1.2,xp=460,gold=290),
 brute("oath_eater","Eater of Oaths","deep",680,36,R("#342a3c","#140e1c","cleaver","#d8a8ff","hood",scale=1.4,bulk=1.3,**WR),speed=1.1,xp=540,gold=340),

 soldier("throne_guard","Throne Guard","throne",720,38,R("#8c7a52","#3a0e0e","greatsword","#ffd98a","great",scale=1.15,
   # the King's Own: dressed from the modular armour (ArmorParts), court plate over black lacquer, gilded by a tint
   parts=dict(body="m", helm="regal", chest="regal", shoulders="regal", arms="black", legs="regal", boots="black"), parts_tint="#e8cf96"),speed=1.22,xp=560,gold=350),
 duelist("kingsblade","Kingsblade","throne",720,39,R("#b89b5e","#3a0e0e","dual","#ffd98a","crown",bulk=0.85,cape=True),speed=1.22,xp=580,gold=365),
 eater("crownless","The Crownless","throne",740,38,R("#4a4038","#1c0808","claws","#ffe8b0","crown",scale=1.25,bulk=0.9,**WR),speed=1.18,xp=620,gold=390),
]
BEAST = dict(helm="beast", weapon="claws", hunch=0.45)
def D(hide, belly, eye, glow, size): return dict(kind="dragon", scale=1.0+size, size=size, hide=hide, belly=belly, eye=eye, glow=glow)
B += [
 # --- courtyard
 giant("gate_colossus","Gate Colossus","courtyard",230,13,R("#6a6860","#2a1a14","greatsword","#ffb060","great",scale=1.75,bulk=1.45,weapon_scale=0.8),xp=160,gold=110),
 double("pike_sergeant","Pike Sergeant","courtyard",230,12,R("#8a8c90","#3a2a22","glaive","#ffb060","kettle"),xp=90,gold=60),
 # --- blackwood
 beast("maulbeast","Blackwood Maulbeast","blackwood",300,16,R("#3a3428","#2a2418","claws","#d8ff9a","beast",scale=1.35,bulk=1.5,hunch=0.5,antlers=True),speed=1.05,xp=170,gold=110),
 twin("veil_dancer","Veil Dancer","blackwood",300,17,R("#4a5040","#c8c4b4","dual","#e8ffe0","veil",bulk=0.8,cape=True,skirt=True),speed=1.05,xp=150,gold=95),
 # --- cathedral
 giant("bell_ringer","The Bell Ringer","cathedral",380,20,R("#6a5630","#3a1410","cleaver","#ff7a3a","hood",scale=1.85,bulk=1.5,apron=True),speed=1.03,el="fire",xp=300,gold=190),
 double("censer_adept","Thurible Adept","cathedral",380,20,R("#8c7a52","#5a1a14","glaive","#ff7a3a","hood",cape=True,weapon_glow="#ff8a3a"),speed=1.08,el="fire",xp=240,gold=150),
 # --- crypt
 beast("crypt_crawler","Crypt Crawler","crypt",470,25,R("#3a4844","#141c1a","claws","#7affc8","beast",scale=1.3,bulk=1.3,hunch=0.6),speed=1.1,xp=300,gold=190),
 twin("tomb_mummer","Tomb Mummer","crypt",470,26,R("#5a6c66","#d8d4c4","dual","#7affc8","veil",bulk=0.8,skirt=True),speed=1.1,xp=290,gold=185),
 # --- roost
 drake("cinder_whelp","Cinder Whelp","roost",540,30,D("#6a3a2a","#c8703a","#ffb040","#ff6a1a",0.62),speed=1.1,xp=420,gold=260),
 giant("brood_keeper","The Brood Keeper","roost",540,28,R("#7a4a34","#2a1410","axe","#ffa040","great",scale=1.8,bulk=1.4,horns=True,ember=True),speed=1.05,el="fire",xp=440,gold=280),
 # --- citadel
 double("rime_glaive","Rime Glaive","citadel",600,32,R("#a8c4d0","#243848","glaive","#8fdcff","crown",cape=True,weapon_glow="#7fd4ff"),speed=1.15,el="frost",xp=420,gold=260),
 beast("hoarbeast","Hoarbeast","citadel",600,33,R("#c8d8e0","#8aa6b4","claws","#8fdcff","beast",scale=1.45,bulk=1.5,hunch=0.5,horns=True,frost=True),speed=1.12,el="frost",xp=440,gold=275),
 drake("frost_drake","Kennel Drake","citadel",600,32,D("#8aa8b8","#d8e8f0","#9fe4ff","#7fd4ff",0.7),speed=1.12,el="frost",xp=460,gold=290,weak="fire"),
 # --- deep
 twin("name_thief","Name-Thief","deep",650,35,R("#3a3040","#120e18","dual","#c08aff","veil",bulk=0.8,cape=True,weapon_glow="#c08aff"),speed=1.18,xp=500,gold=310),
 giant("the_unburied","The Unburied","deep",660,34,R("#3c3444","#140e1c","cleaver","#d8a8ff","hood",scale=1.9,bulk=1.4,maw=True),speed=1.08,xp=600,gold=380),
 # --- throne
 double("herald","Herald of the Court","throne",720,37,R("#b89b5e","#3a0e0e","glaive","#ffd98a","crown",cape=True,skirt=True),speed=1.2,xp=600,gold=375),
 giant("throne_colossus","The King's Shadow","throne",740,37,R("#2a2620","#1c0808","greatsword","#ffd98a","crown",scale=1.9,bulk=1.4,cape=True),speed=1.12,xp=700,gold=440),
]
# ---------------------------------------------------------------- 1 Ashen Sentinel
B.append(dict(id="ashen_sentinel", name="The Ashen Sentinel", title="Warden of the Fallen Courtyard", region="courtyard", boss=True,
 hp=560, armor=0.1, posture=100, patience=3, adapt=0.5, idle=[1.0,1.7], weak="frost", xp=400, gold=300,
 loot=[["w_ashen_great",1.0],["s_tower",0.6],["a_ash_chest",0.5],["r_ember",0.5]], music="combat_a", arena="courtyard",
 intro="A gate sergeant. They told him the post was for one winter.",
 rig=dict(scale=1.45,bulk=1.25,metal="#3e3a37",cloth="#2a1410",weapon="greatsword",eye="#ff6a2a",helm="great",crest="plume",ember=True,cape=True),
 punish=A("D",0.55,22,swing=0.28),
 phases=[
  dict(at=1.0, speed=1.0, combos=[
   C("sweep_l",3,[A("L",1.25,20)],1.5),
   C("sweep_r",3,[A("R",1.25,20)],1.5),
   C("overhead",3,[A("D",1.45,28,swing=0.34,kind="slam")],1.8),
   C("rise",2,[A("U",1.2,18)],1.4),
   C("two_sweep",2,[A("L",1.2,18),A("R",0.9,20)],1.7,tags=("anti_dodge",)),
   # the gatekeeper's drill: formal, crossing cuts; a thrust to hold the line; a step back that sweeps
   C("drill_cross",2,[A("DL",1.15,20),A("DR",0.85,20)],1.6,tags=("anti_dodge",)),
   C("gate_thrust",2,[A("U",1.0,22,swing=0.22,kind="lunge")],1.4,range="far"),
   C("give_ground",2,[A("R",1.0,18,kind="sweep")],0.6,retreat=True),
   # mixed answers: no single defence carries the whole string
   C("watch_change",2,[A("L",1.2,16,kind="sweep",parry=False),A("U",0.95,22,swing=0.22,kind="lunge",unblockable=True,parry=False,dodge="R")],1.6,tags=("anti_block",)),
  ]),
  dict(at=0.5, speed=1.08, roar="The Sentinel's armour splits. Embers pour from the seams.", combos=[
   C("ember_charge",3,[A("D",1.1,30,kind="lunge",element="fire")],1.6,range="far"),
   C("rising_cross",2,[A("UL",1.0,22),A("DR",0.8,24),A("U",0.8,20)],1.9,tags=("anti_dodge",)),
   C("give_ground",2,[A("L",0.95,20,kind="sweep",element="fire")],0.6,retreat=True),
   C("sweep_l",2,[A("L",1.15,22,element="fire")],1.4),
   C("sweep_r",2,[A("R",1.15,22,element="fire")],1.4),
   C("overhead",3,[A("D",1.4,32,swing=0.34,kind="slam",element="fire")],1.8),
   C("three",3,[A("L",1.1,20),A("R",0.85,20),A("D",1.0,30,kind="slam")],2.0,tags=("anti_dodge",)),
   C("delayed",2,[A("D",2.1,34,swing=0.26,kind="slam")],1.9,tags=("anti_parry",)),
   C("pommel",2,[A("U",0.95,16,guard=75,kind="thrust")],1.3,tags=("anti_block",)),
   C("cinder_wave",1,[A("L",1.5,30,unblockable=True,dodge="none",kind="sweep",element="fire")],1.8,tags=("anti_block","anti_dodge")),
   # block the low sweep, step off the thrust, turn the overhead
   C("gate_drill",3,[A("R",1.15,18,kind="sweep",parry=False,dodge="none"),A("U",0.9,24,swing=0.22,kind="lunge",unblockable=True,parry=False,dodge="L"),A("D",1.0,30,swing=0.34,kind="slam",dodge="none")],2.0,tags=("anti_dodge",)),
   C("bar_the_way",2,[A("U",1.0,22,swing=0.22,kind="lunge",unblockable=True,parry=False,dodge="R"),A("DL",0.9,24)],1.7,tags=("anti_block",)),
  ]),
  # the last order: he stops giving ground, and every pattern is the drill at full speed
  dict(at=0.22, speed=1.16, roar="He plants the blade and speaks the oath of the gate one last time.", combos=[
   C("final_watch",3,[A("L",1.05,22),A("R",0.8,22),A("DL",0.8,24),A("D",0.95,34,kind="slam",element="fire")],2.3,tags=("anti_dodge",)),
   C("drill_cross",3,[A("DL",1.0,24),A("DR",0.75,24)],1.5,tags=("anti_dodge",)),
   C("ember_charge",3,[A("D",1.0,32,kind="lunge",element="fire")],1.5,range="far"),
   C("delayed",2,[A("D",2.0,38,swing=0.26,kind="slam")],1.9,tags=("anti_parry",)),
   C("pommel",2,[A("U",0.9,18,guard=80,kind="thrust")],1.3,tags=("anti_block",)),
   C("oath",1,[A("D",1.7,40,unblockable=True,kind="slam",element="fire")],2.2,tags=("anti_block",)),
   C("last_drill",3,[A("L",1.05,20,kind="sweep",parry=False,dodge="none"),A("U",0.85,26,swing=0.22,kind="lunge",unblockable=True,parry=False,dodge="R"),A("D",0.95,34,swing=0.34,kind="slam",dodge="none",element="fire")],2.1,tags=("anti_dodge",)),
  ])]))
# ---------------------------------------------------------------- 2 Hollow Executioner
B.append(dict(id="hollow_executioner", name="The Hollow Executioner", title="Last Justice of the Blackwood", region="blackwood", boss=True,
 hp=900, armor=0.12, posture=110, patience=2, adapt=0.8, idle=[0.8,1.4], weak="fire", xp=700, gold=480,
 loot=[["w_headsman",1.0],["x_tooth",0.7],["a_black_chest",0.5],["a_black_helm",0.5]], music="combat_a", arena="blackwood",
 intro="The sentences were all passed long ago. He is only catching up.",
 rig=dict(scale=1.35,bulk=1.5,metal="#2c2a2a",cloth="#3a0c0c",weapon="cleaver",eye="#d8d0c0",helm="hood",apron=True),
 punish=A("DL",0.5,26,swing=0.25),
 phases=[
  dict(at=1.0, speed=1.0, combos=[
   C("hack_l",3,[A("DL",1.0,24)],1.3),
   C("hack_r",3,[A("DR",1.0,24)],1.3),
   C("held_chop",3,[A("D",1.9,36,swing=0.24,kind="slam")],1.7,tags=("anti_parry",)),
   C("breaker",3,[A("D",1.2,22,guard=95,kind="slam")],1.4,tags=("anti_block",)),
   C("hack_hack",2,[A("DL",0.95,22),A("DR",0.7,22)],1.5,tags=("anti_dodge",)),
  ]),
  dict(at=0.55, speed=1.12, roar="He drags the cleaver through the roots. Something under the wood answers.", combos=[
   C("hack_l",2,[A("DL",0.9,26)],1.2),
   C("hack_r",2,[A("DR",0.9,26)],1.2),
   C("feint_chop",3,[A("D",2.3,40,swing=0.22,kind="slam")],1.7,tags=("anti_parry",)),
   C("breaker2",3,[A("D",1.1,22,guard=90,kind="slam"),A("U",0.8,22,guard=90,kind="thrust")],1.6,tags=("anti_block",)),
   C("frenzy",3,[A("DL",0.9,22),A("DR",0.65,22),A("DL",0.65,22),A("D",1.3,34,swing=0.24,kind="slam")],2.2,tags=("anti_dodge",)),
   C("reap",2,[A("R",1.4,38,unblockable=True,dodge="none",kind="sweep")],1.8,tags=("anti_block","anti_dodge")),
  ]),
  # the docket is nearly cleared: he reads the sentence aloud between blows and gives no ground
  dict(at=0.25, speed=1.2, roar="He stops, sets the cleaver down, and recites a name. It is not yours. He picks the cleaver up again.", combos=[
   C("hack_l",2,[A("DL",0.8,28)],1.1),
   C("hack_r",2,[A("DR",0.8,28)],1.1),
   C("due_process",3,[A("DL",0.85,24),A("DR",0.6,24),A("DL",0.6,24),A("DR",0.6,24),A("D",1.2,38,swing=0.24,kind="slam")],2.3,tags=("anti_dodge",)),
   C("feint_chop",3,[A("D",2.4,44,swing=0.22,kind="slam")],1.7,tags=("anti_parry",)),
   C("breaker2",3,[A("D",1.0,24,guard=100,kind="slam"),A("U",0.75,24,guard=100,kind="thrust")],1.5,tags=("anti_block",)),
   C("seize",2,[A("U",1.2,30,unblockable=True,parry=False,dodge="R",kind="thrust")],1.7,tags=("anti_block","anti_parry")),
   C("reap",2,[A("R",1.3,40,unblockable=True,dodge="none",kind="sweep")],1.8,tags=("anti_block","anti_dodge")),
  ])]))
# ---------------------------------------------------------------- 3 Crimson Widow
B.append(dict(id="crimson_widow", name="The Crimson Widow", title="Commander of the Last Rising", region="cathedral", boss=True,
 hp=980, armor=0.05, posture=85, patience=2, adapt=1.0, idle=[0.5,1.0], weak=None, xp=1000, gold=650,
 loot=[["w_twin_fangs",1.0],["r_widow",0.7],["a_vigil_gauntlets",0.5]], music="combat_a", arena="cathedral_steps",
 intro="She led the rising against the Everbound. Something of theirs has kept her alive to regret it.",
 rig=dict(scale=1.12,bulk=0.78,metal="#5a1616",cloth="#7a1010",weapon="dual",eye="#ff4a4a",helm="veil",cape=True,skirt=True),
 punish=A("L",0.4,18,swing=0.2),
 phases=[
  dict(at=1.0, speed=1.0, combos=[
   C("flick_l",2,[A("L",0.7,15,swing=0.22)],1.0),
   C("flick_r",2,[A("R",0.7,15,swing=0.22)],1.0),
   C("cross",3,[A("DL",0.7,14,swing=0.22),A("DR",0.45,14,swing=0.22)],1.2),
   C("triple",3,[A("L",0.7,13,swing=0.22),A("R",0.45,13,swing=0.22),A("U",0.5,16,swing=0.22)],1.4,tags=("anti_dodge",)),
   C("lunge",2,[A("U",0.8,22,swing=0.2,kind="thrust")],1.2,range="far"),
   C("step_back",2,[A("R",0.65,14,swing=0.22)],0.5,retreat=True),
   C("pierce",1,[A("U",1.0,20,guard=70,swing=0.2,kind="thrust")],1.2,tags=("anti_block",)),
  ]),
  dict(at=0.5, speed=1.15, roar="She tears the feed line from her collar. Whatever has been keeping her alive, she is done owing it.", combos=[
   C("cross",2,[A("DL",0.62,15,swing=0.2),A("DR",0.42,15,swing=0.2)],1.1),
   C("quad",3,[A("L",0.65,13,swing=0.2),A("R",0.42,13,swing=0.2),A("DL",0.42,13,swing=0.2),A("DR",0.42,16,swing=0.2)],1.5,tags=("anti_dodge",)),
   C("stutter",3,[A("L",0.6,14,swing=0.2),A("R",1.25,22,swing=0.18)],1.3,tags=("anti_parry",)),
   C("lunge",3,[A("U",0.7,24,swing=0.2,kind="thrust")],1.1,range="far"),
   C("step_back",2,[A("L",0.6,15,swing=0.2)],0.4,retreat=True),
   C("pierce",2,[A("U",0.9,20,guard=80,swing=0.2,kind="thrust")],1.1,tags=("anti_block",)),
   C("red_dance",2,[A("L",0.9,26,unblockable=True,dodge="L",parry=False,kind="sweep"),A("R",0.7,26,unblockable=True,dodge="R",parry=False,kind="sweep")],1.7,tags=("anti_block","anti_parry")),
  ])]))
# ---------------------------------------------------------------- 4 Cathedral Beast
B.append(dict(id="cathedral_beast", name="The Cathedral Beast", title="Keeper of the Lower Works", region="cathedral", boss=True,
 hp=1300, armor=0.08, posture=130, patience=3, adapt=0.9, idle=[0.8,1.5], weak="fire", xp=1500, gold=900,
 loot=[["w_censer_sword",1.0],["x_bell",0.7],["s_reliquary",0.6],["a_vigil_chest",0.5]], music="combat_b", arena="cathedral",
 intro="It was made to keep what lies under the cathedral. Nobody remembers telling it to stop.",
 rig=dict(scale=1.75,bulk=1.7,metal="#8c7a52",cloth="#4a4038",weapon="claws",eye="#ffe08a",helm="beast",hunch=0.5,horns=True),
 punish=A("L",0.5,26,swing=0.25,kind="sweep"),
 phases=[
  dict(at=1.0, speed=1.0, combos=[
   C("rake_l",3,[A("L",1.0,24,kind="sweep")],1.3),
   C("rake_r",3,[A("R",1.0,24,kind="sweep")],1.3),
   C("double_rake",3,[A("L",1.0,22,kind="sweep"),A("R",0.7,22,kind="sweep")],1.5,tags=("anti_dodge",)),
   C("slam",3,[A("D",1.5,38,unblockable=True,parry=False,dodge="any",kind="slam")],1.9,tags=("anti_block","anti_parry")),
   C("pounce",3,[A("D",1.2,30,kind="lunge",guard=70)],1.5,range="far"),
   C("recoil",1,[A("U",0.9,20,kind="sweep")],0.5,retreat=True),
  ]),
  dict(at=0.6, speed=1.1, roar="The bell above tolls once, by itself. The Beast rises onto two legs.", combos=[
   C("rake_l",2,[A("L",0.9,26,kind="sweep")],1.2),
   C("rake_r",2,[A("R",0.9,26,kind="sweep")],1.2),
   C("flurry",3,[A("L",0.9,22,kind="sweep"),A("R",0.6,22,kind="sweep"),A("L",0.6,22,kind="sweep"),A("D",1.2,36,unblockable=True,parry=False,kind="slam")],2.1,tags=("anti_dodge","anti_block")),
   C("slam",2,[A("D",1.4,40,unblockable=True,parry=False,dodge="any",kind="slam")],1.8,tags=("anti_block","anti_parry")),
   C("held_slam",2,[A("D",2.3,44,unblockable=True,parry=False,dodge="any",swing=0.24,kind="slam")],1.9,tags=("anti_parry",)),
   C("pounce",3,[A("D",1.05,32,kind="lunge",guard=80)],1.4,range="far"),
   C("recoil",2,[A("U",0.8,22,kind="sweep")],0.4,retreat=True),
   C("gore",2,[A("U",1.2,34,unblockable=True,dodge="L",kind="lunge")],1.6,tags=("anti_block",)),
  ])]))
# ---------------------------------------------------------------- optional: Gravewarden
B.append(dict(id="gravewarden", name="The Gravewarden", title="Keeper of the Sunken Crypt", region="crypt", boss=True,
 hp=2000, armor=0.18, posture=140, patience=3, adapt=0.9, idle=[0.9,1.5], weak="fire", xp=1900, gold=1100,
 loot=[["w_crypt_great",1.0],["a_vigil_legs",0.5],["a_vigil_helm",0.5],["r_iron",0.3]], music="combat_b", arena="crypt",
 intro="He knows what is kept down here, and he has been gentle with it for a very long time.",
 rig=dict(scale=1.5,bulk=1.3,metal="#48564e",cloth="#1c2624",weapon="greatsword",eye="#7affc8",helm="great",crest="none",cape=True,lantern=True),
 punish=A("U",0.5,28,swing=0.25,kind="thrust"),
 phases=[
  dict(at=1.0, speed=1.0, combos=[
   C("sweep_l",3,[A("L",1.1,28)],1.4),
   C("sweep_r",3,[A("R",1.1,28)],1.4),
   C("spade",3,[A("D",1.3,36,guard=90,kind="slam")],1.6,tags=("anti_block",)),
   C("bury",2,[A("D",2.0,42,swing=0.25,kind="slam")],1.7,tags=("anti_parry",)),
   C("rise_fall",3,[A("U",1.0,26),A("D",0.9,34,kind="slam")],1.7,tags=("anti_dodge",)),
  ]),
  dict(at=0.5, speed=1.12, roar="The water rises to your knees. Under it, row on row, the storage lamps come on.", combos=[
   C("sweep_l",2,[A("L",1.0,30)],1.3),
   C("sweep_r",2,[A("R",1.0,30)],1.3),
   C("spade",3,[A("D",1.2,36,guard=100,kind="slam")],1.5,tags=("anti_block",)),
   C("bury",3,[A("D",2.2,46,swing=0.24,kind="slam")],1.7,tags=("anti_parry",)),
   C("four",3,[A("L",1.0,26),A("R",0.75,26),A("U",0.75,26),A("D",1.0,38,kind="slam")],2.1,tags=("anti_dodge",)),
   C("tide",2,[A("R",1.5,40,unblockable=True,dodge="none",kind="sweep")],1.8,tags=("anti_block","anti_dodge")),
  ]),
  # he stops defending the vault and starts apologising to it: slower to begin, heavier, and he will not be moved
  dict(at=0.22, speed=1.05, roar="He turns his back on you for a moment and lays a hand on the nearest tomb. Then he turns round.", combos=[
   C("lay_to_rest",3,[A("D",2.4,54,swing=0.24,kind="slam")],1.8,tags=("anti_parry",)),
   C("spade",3,[A("D",1.15,40,guard=120,kind="slam")],1.5,tags=("anti_block",)),
   C("six_feet",3,[A("L",0.95,28),A("R",0.7,28),A("L",0.7,28),A("U",0.75,28),A("D",0.95,42,kind="slam")],2.4,tags=("anti_dodge",)),
   C("toll",2,[A("U",1.3,34,kind="lunge")],1.6,range="far"),
   C("tide",2,[A("L",1.4,42,unblockable=True,dodge="none",kind="sweep")],1.8,tags=("anti_block","anti_dodge")),
   C("sweep_l",2,[A("L",0.95,32)],1.3),
   C("sweep_r",2,[A("R",0.95,32)],1.3),
  ])]))
# ---------------------------------------------------------------- 5 Frostbound King
B.append(dict(id="frostbound_king", name="The Frostbound King", title="Sovereign of the Frozen Citadel", region="citadel", boss=True,
 hp=2100, armor=0.2, posture=150, patience=3, adapt=1.0, idle=[0.9,1.5], weak="fire", xp=2600, gold=1500,
 loot=[["w_frost_great",1.0],["s_rime",0.6],["x_tear",0.7],["a_frost_chest",0.6],["r_frost",0.5]], music="combat_b", arena="citadel",
 intro="One of the first to live forever. He tried to stop. This was as close as he could get.",
 rig=dict(scale=1.6,bulk=1.3,metal="#8fb0c0",cloth="#243848",weapon="greatsword",weapon_glow="#7fd4ff",eye="#9fe4ff",helm="crown",cape=True,frost=True),
 punish=A("U",0.5,30,swing=0.25,kind="thrust",element="frost"),
 phases=[
  dict(at=1.0, speed=1.0, combos=[
   C("sweep_l",3,[A("L",1.15,30,element="frost")],1.4),
   C("sweep_r",3,[A("R",1.15,30,element="frost")],1.4),
   C("verdict",3,[A("D",1.5,42,swing=0.32,kind="slam",element="frost")],1.8),
   C("two",3,[A("DL",1.1,28,element="frost"),A("DR",0.8,28,element="frost")],1.6,tags=("anti_dodge",)),
   C("sceptre",2,[A("U",1.0,24,guard=100,kind="thrust")],1.3,tags=("anti_block",)),
  ]),
  dict(at=0.66, speed=1.1, roar="Frost climbs the walls. Your breath hangs in front of you and stays there.", combos=[
   C("sweep_l",2,[A("L",1.05,32,element="frost")],1.3),
   C("sweep_r",2,[A("R",1.05,32,element="frost")],1.3),
   C("held_verdict",3,[A("D",2.2,48,swing=0.24,kind="slam",element="frost")],1.8,tags=("anti_parry",)),
   C("three",3,[A("DL",1.05,28,element="frost"),A("DR",0.75,28,element="frost"),A("U",0.8,30,element="frost")],1.8,tags=("anti_dodge",)),
   C("sceptre",2,[A("U",0.95,24,guard=110,kind="thrust")],1.3,tags=("anti_block",)),
   C("glacier",2,[A("L",1.5,44,unblockable=True,dodge="none",kind="sweep",element="frost")],1.8,tags=("anti_block","anti_dodge")),
  ]),
  dict(at=0.33, speed=1.2, roar="The seals he froze himself behind give way. He looks almost relieved.", combos=[
   C("sweep_l",2,[A("L",0.95,34,element="frost")],1.2),
   C("sweep_r",2,[A("R",0.95,34,element="frost")],1.2),
   C("held_verdict",3,[A("D",2.4,52,swing=0.22,kind="slam",element="frost")],1.8,tags=("anti_parry",)),
   C("blizzard",3,[A("L",1.0,28,element="frost"),A("R",0.7,28,element="frost"),A("DL",0.7,28,element="frost"),A("DR",0.7,28,element="frost"),A("D",1.1,44,kind="slam",element="frost")],2.3,tags=("anti_dodge",)),
   C("glacier2",3,[A("L",1.4,44,unblockable=True,dodge="none",kind="sweep",element="frost"),A("D",1.3,46,unblockable=True,parry=False,dodge="any",kind="slam",element="frost")],2.0,tags=("anti_block","anti_dodge")),
   C("sceptre",2,[A("U",0.9,26,guard=120,kind="thrust")],1.2,tags=("anti_block",)),
  ])]))
# ---------------------------------------------------------------- 6 Forgotten Monarch
B.append(dict(id="forgotten_monarch", name="The Forgotten Monarch", title="Steward of the Crown", region="throne", boss=True,
 hp=2500, armor=0.15, posture=160, patience=2, adapt=1.4, idle=[0.6,1.2], weak=None, xp=5000, gold=3000,
 loot=[["w_monarch",1.0],["r_crown",1.0],["a_regal_chest",0.7],["a_regal_helm",0.7]], music="final", arena="throne",
 intro="He was never a king. He was the one left to keep the machines running.",
 rig=dict(scale=1.5,bulk=1.1,metal="#b89b5e",cloth="#3a0e0e",weapon="sword",weapon_glow="#ffd98a",eye="#ffffff",helm="crown",cape=True,skirt=True,regal=True),
 punish=A("R",0.42,30,swing=0.22),
 phases=[
  dict(at=1.0, speed=1.0, combos=[
   C("cut_l",2,[A("L",0.95,30)],1.2),
   C("cut_r",2,[A("R",0.95,30)],1.2),
   C("decree",3,[A("D",1.3,40,kind="slam")],1.5),
   C("court",3,[A("L",0.9,26),A("R",0.65,26),A("U",0.7,30)],1.6,tags=("anti_dodge",)),
   C("patience",3,[A("DL",2.0,44,swing=0.22)],1.5,tags=("anti_parry",)),
   C("gavel",2,[A("U",0.95,24,guard=110,kind="thrust")],1.2,tags=("anti_block",)),
  ]),
  dict(at=0.66, speed=1.12, roar="The steward stands up from the machine at last. Every light in the hall turns to follow him.", combos=[
   C("court",3,[A("L",0.85,28),A("R",0.6,28),A("DL",0.6,28),A("DR",0.6,32)],1.7,tags=("anti_dodge",)),
   C("patience",3,[A("DR",2.2,46,swing=0.2)],1.4,tags=("anti_parry",)),
   C("stutter",3,[A("L",0.8,26),A("D",1.5,40,swing=0.22,kind="slam")],1.5,tags=("anti_parry",)),
   C("gavel",2,[A("U",0.9,24,guard=120,kind="thrust")],1.2,tags=("anti_block",)),
   C("edict",3,[A("R",1.3,44,unblockable=True,dodge="none",kind="sweep")],1.6,tags=("anti_block","anti_dodge")),
   C("withdraw",2,[A("L",0.7,24)],0.4,retreat=True),
   C("advance",3,[A("U",0.8,36,kind="lunge")],1.3,range="far"),
  ]),
  dict(at=0.33, speed=1.22, roar="The Crown burns white. He is no longer running the machine. It is running him.", combos=[
   C("court",3,[A("L",0.8,30),A("R",0.55,30),A("DL",0.55,30),A("DR",0.55,30),A("D",0.9,44,kind="slam")],1.9,tags=("anti_dodge",)),
   C("patience",3,[A("D",2.5,54,swing=0.2,kind="slam")],1.5,tags=("anti_parry",)),
   C("stutter2",3,[A("L",0.75,28),A("R",1.4,34,swing=0.2),A("U",0.6,32)],1.6,tags=("anti_parry",)),
   C("edict2",3,[A("R",1.2,44,unblockable=True,dodge="none",kind="sweep"),A("L",0.9,44,unblockable=True,dodge="none",kind="sweep")],1.8,tags=("anti_block","anti_dodge")),
   C("abdicate",2,[A("D",1.3,50,unblockable=True,parry=False,dodge="any",kind="slam")],1.7,tags=("anti_block","anti_parry")),
   C("gavel",2,[A("U",0.85,26,guard=130,kind="thrust")],1.1,tags=("anti_block",)),
   C("withdraw",2,[A("R",0.65,26)],0.4,retreat=True),
   C("advance",3,[A("U",0.7,40,kind="lunge")],1.2,range="far"),
  ])]))
# ---------------------------------------------------------------- optional: Pale Huntsman
B.append(dict(id="pale_huntsman", name="The Pale Huntsman", title="He Who Follows", region="blackwood", boss=True,
 hp=820, armor=0.05, posture=90, patience=2, adapt=1.0, idle=[0.6,1.2], weak="fire", xp=800, gold=520,
 loot=[["w_pilgrim_blades",1.0],["a_black_legs",0.6],["a_black_gauntlets",0.6]], music="combat_a", arena="blackwood",
 intro="You heard him three trees back. He let you.",
 rig=dict(scale=1.2,bulk=0.85,metal="#5a6058",cloth="#c8c4b4",weapon="axe",eye="#e8ffe0",helm="hood",cape=True,antlers=True),
 punish=A("R",0.45,20,swing=0.22),
 phases=[dict(at=1.0, speed=1.0, combos=[
   C("hew_l",3,[A("DL",0.85,20)],1.2),
   C("hew_r",3,[A("DR",0.85,20)],1.2),
   C("stalk",3,[A("U",0.9,26,kind="lunge")],1.2,range="far"),
   C("fade",3,[A("L",0.7,18)],0.4,retreat=True),
   C("wait",2,[A("D",1.9,32,swing=0.22,kind="slam")],1.5,tags=("anti_parry",)),
   C("snare",2,[A("U",0.9,16,guard=80,kind="thrust"),A("DL",0.7,22)],1.4,tags=("anti_block",)),
   C("hew3",2,[A("DL",0.8,18),A("DR",0.6,18),A("DL",0.6,20)],1.5,tags=("anti_dodge",)),
 ]),
 # wounded, he stops testing and starts hunting: always leaving, always coming back from range
 dict(at=0.5, speed=1.1, roar="He wipes the axe on his sleeve and steps back among the trees. You lose him for a moment.", combos=[
   C("stalk",4,[A("U",0.85,28,kind="lunge")],1.1,range="far"),
   C("run_down",3,[A("DL",0.9,24,kind="lunge"),A("DR",0.6,24)],1.4,range="far",tags=("anti_dodge",)),
   C("fade",3,[A("L",0.65,20)],0.4,retreat=True),
   C("fade_r",3,[A("R",0.65,20)],0.4,retreat=True),
   C("hew3",3,[A("DL",0.75,20),A("DR",0.55,20),A("D",0.7,26,kind="slam")],1.5,tags=("anti_dodge",)),
   C("wait",2,[A("D",2.0,36,swing=0.22,kind="slam")],1.5,tags=("anti_parry",)),
   C("snare",2,[A("U",0.85,18,guard=90,kind="thrust"),A("DL",0.65,24)],1.4,tags=("anti_block",)),
   C("gralloch",1,[A("UL",1.4,34,unblockable=True,kind="sweep")],1.7,tags=("anti_block",)),
 ])]))
os.makedirs("data", exist_ok=True)
# ---------------------------------------------------------------- Vharn, the Cinder Wyrm
def breath(dir, windup, dmg, el="fire", **k):
    # a sweeping gout: cannot be blocked or parried, only stepped out of
    return A(dir, windup, dmg, unblockable=True, parry=False, kind="breath", element=el, swing=0.4, **k)
B.append(dict(id="cinder_wyrm", name="Veyrath, the Cinder Wyrm", title="The Siege That Outlived Its War", region="roost", boss=True,
 hp=1650, armor=0.22, posture=170, patience=3, adapt=0.9, idle=[0.9,1.6], weak="frost", xp=2400, gold=1400,
 loot=[["w_wyrmfang",1.0],["s_scale",0.7],["a_wyrm_chest",0.7],["a_wyrm_helm",0.6],["r_brood",0.5]], music="combat_b", arena="roost",
 intro="Built to break sieges, and woken under the mountain when there was nothing left to besiege.",
 rig=dict(kind="dragon",scale=2.3,size=1.25,hide="#5a2a20",belly="#b8602a",eye="#ffb040",glow="#ff5a14",wings=True),
 punish=A("U",0.5,30,swing=0.24,kind="bite"),
 phases=[
  dict(at=1.0, speed=1.0, combos=[
   C("snap_l",3,[A("L",1.0,30,kind="bite")],1.4),
   C("snap_r",3,[A("R",1.0,30,kind="bite")],1.4),
   C("maul",3,[A("D",1.4,42,kind="slam")],1.7),
   C("claws",3,[A("DL",1.0,28,kind="sweep"),A("DR",0.75,28,kind="sweep")],1.6,tags=("anti_dodge",)),
   C("gout_l",3,[breath("L",1.5,44)],1.8,tags=("anti_block","anti_parry")),
   C("gout_r",3,[breath("R",1.5,44)],1.8,tags=("anti_block","anti_parry")),
   C("tail",2,[A("R",1.2,34,guard=110,kind="sweep")],1.4,tags=("anti_block",)),
  ]),
  dict(at=0.6, speed=1.08, roar="She takes the air. The roost drops away beneath her and the wind turns hot.", combos=[
   C("stoop",4,[A("D",1.3,46,kind="lunge")],1.6,range="far"),
   C("strafe",3,[breath("L",1.6,46,dodge="L"),breath("R",1.1,46,dodge="R")],2.0,range="far",tags=("anti_block","anti_parry")),
   C("snap_snap",3,[A("L",0.95,30,kind="bite"),A("R",0.7,30,kind="bite"),A("U",0.8,36,kind="bite")],1.7,tags=("anti_dodge",)),
   C("maul_held",3,[A("D",2.1,50,swing=0.26,kind="slam")],1.7,tags=("anti_parry",)),
   C("gout_l",2,[breath("L",1.4,46)],1.7,tags=("anti_block","anti_parry")),
   C("gout_r",2,[breath("R",1.4,46)],1.7,tags=("anti_block","anti_parry")),
   C("take_wing",3,[A("U",0.9,30,kind="sweep")],0.5,retreat=True),
  ]),
  dict(at=0.28, speed=1.15, roar="Her wing is torn through. She will not fly again. She does not need to.", combos=[
   C("frenzy",3,[A("L",0.9,32,kind="bite"),A("R",0.65,32,kind="bite"),A("DL",0.65,30,kind="sweep"),A("DR",0.65,30,kind="sweep"),A("D",1.1,48,kind="slam")],2.2,tags=("anti_dodge",)),
   C("maul_held",3,[A("D",2.3,54,swing=0.24,kind="slam")],1.7,tags=("anti_parry",)),
   C("inferno",3,[breath("L",1.3,48,dodge="L"),breath("R",1.0,48,dodge="R"),breath("D",1.2,52,dodge="any")],2.2,tags=("anti_block","anti_parry")),
   C("tail",2,[A("R",1.1,36,guard=130,kind="sweep")],1.3,tags=("anti_block",)),
   C("snap_l",2,[A("L",0.9,34,kind="bite")],1.2),
   C("snap_r",2,[A("R",0.9,34,kind="bite")],1.2),
  ])]))
# ---------------------------------------------------------------- optional: the Rimewyrm
B.append(dict(id="rimewyrm", name="Skeldra, the White Ruin", title="What the King Kept Chained", region="citadel", boss=True,
 hp=1500, armor=0.2, posture=160, patience=3, adapt=0.9, idle=[0.9,1.5], weak="fire", xp=2600, gold=1500,
 loot=[["w_rime_sword",1.0],["a_frost_legs",0.6],["a_frost_gauntlets",0.6]], music="combat_b", arena="citadel",
 intro="The chain froze through an age ago. It stayed anyway. It had been told to.",
 rig=dict(kind="dragon",scale=2.2,size=1.15,hide="#8aa8b8",belly="#d8e8f0",eye="#9fe4ff",glow="#7fd4ff",wings=True),
 punish=A("U",0.5,30,swing=0.24,kind="bite",element="frost"),
 phases=[
  dict(at=1.0, speed=1.0, combos=[
   C("snap_l",3,[A("L",1.0,30,kind="bite",element="frost")],1.4),
   C("snap_r",3,[A("R",1.0,30,kind="bite",element="frost")],1.4),
   C("maul",3,[A("D",1.4,42,kind="slam",element="frost")],1.7),
   C("hoar_l",3,[breath("L",1.5,40,el="frost")],1.8,tags=("anti_block","anti_parry")),
   C("hoar_r",3,[breath("R",1.5,40,el="frost")],1.8,tags=("anti_block","anti_parry")),
   C("claws",3,[A("DL",1.0,28,kind="sweep"),A("DR",0.75,28,kind="sweep")],1.6,tags=("anti_dodge",)),
  ]),
  dict(at=0.5, speed=1.12, roar="The chain snaps. It looks at the broken link for a long moment, and then at you.", combos=[
   C("snap3",3,[A("L",0.9,30,kind="bite",element="frost"),A("R",0.65,30,kind="bite",element="frost"),A("U",0.75,36,kind="bite",element="frost")],1.7,tags=("anti_dodge",)),
   C("maul_held",3,[A("D",2.2,50,swing=0.25,kind="slam",element="frost")],1.7,tags=("anti_parry",)),
   C("whiteout",3,[breath("L",1.3,42,el="frost",dodge="L"),breath("R",1.0,42,el="frost",dodge="R")],2.0,tags=("anti_block","anti_parry")),
   C("stoop",3,[A("D",1.2,44,kind="lunge",element="frost")],1.5,range="far"),
   C("take_wing",2,[A("U",0.9,30,kind="sweep")],0.5,retreat=True),
   C("chain_lash",2,[A("R",1.1,30,guard=130,kind="sweep")],1.3,tags=("anti_block",)),
  ])]))
# ---------------------------------------------------------------- The Devourer of Names
# ---------------------------------------------------------------- Azhurion, the third dragon (optional, above the throne hall)
B.append(dict(id="azhurion", name="Azhurion, the Last Wing", title="The Oldest Thing They Built", region="throne", boss=True,
 hp=2100, armor=0.28, posture=190, patience=3, adapt=1.0, idle=[0.8,1.4], weak="frost", xp=3600, gold=2200,
 loot=[["w_wyrmfang",1.0],["w_starfall",0.5]], music="combat_b", arena="throne",
 intro="Part animal, part armour, part engine. It was the first, and nobody ever wrote down how to stop it.",
 rig=dict(kind="dragon",scale=2.45,size=1.2,hide="#2e2c30",belly="#8a7448",eye="#ffe9b0",glow="#ffd27a",wings=True),
 punish=A("U",0.5,34,swing=0.22,kind="bite"),
 phases=[
  # an engine's manners: exact, evenly spaced, the same angle twice so the third can be different
  dict(at=1.0, speed=1.0, combos=[
   C("measure_l",3,[A("L",1.1,32,kind="sweep")],1.4),
   C("measure_r",3,[A("R",1.1,32,kind="sweep")],1.4),
   C("metronome",3,[A("DL",1.0,30,kind="sweep"),A("DL",0.8,30,kind="sweep"),A("DR",0.8,34,kind="sweep")],1.8,tags=("anti_dodge",)),
   C("press",3,[A("D",1.5,46,kind="slam")],1.7),
   C("lance",3,[breath("L",1.5,42,el="fire")],1.8,tags=("anti_block","anti_parry")),
   C("lance_r",3,[breath("R",1.5,42,el="fire")],1.8,tags=("anti_block","anti_parry")),
   C("dive",3,[A("D",1.2,46,kind="lunge")],1.5,range="far"),
  ]),
  dict(at=0.6, speed=1.1, roar="Plates along its spine lift and lock. Something inside it changes gear.", combos=[
   C("metronome",3,[A("DL",0.95,32,kind="sweep"),A("DL",0.75,32,kind="sweep"),A("DR",0.75,36,kind="sweep"),A("U",0.8,36,kind="bite")],2.0,tags=("anti_dodge",)),
   C("held_press",3,[A("D",2.3,54,swing=0.24,kind="slam")],1.8,tags=("anti_parry",)),
   C("crossfire",3,[breath("L",1.3,44,el="fire",dodge="L"),breath("R",1.0,44,el="fire",dodge="R")],2.0,tags=("anti_block","anti_parry")),
   C("tail_gate",2,[A("R",1.1,32,guard=140,kind="sweep")],1.3,tags=("anti_block",)),
   C("dive",3,[A("D",1.1,48,kind="lunge")],1.4,range="far"),
   C("take_wing",2,[A("U",0.9,32,kind="sweep")],0.5,retreat=True),
  ]),
  dict(at=0.25, speed=1.18, roar="The engine in its chest is failing. It fights like something that knows it is the last.", combos=[
   C("last_measure",3,[A("L",0.9,34,kind="sweep"),A("R",0.7,34,kind="sweep"),A("DL",0.7,36,kind="sweep"),A("D",0.9,50,kind="slam")],2.3,tags=("anti_dodge",)),
   C("held_press",2,[A("D",2.1,58,swing=0.24,kind="slam")],1.8,tags=("anti_parry",)),
   C("crossfire",3,[breath("L",1.2,46,el="fire",dodge="L"),breath("R",0.95,46,el="fire",dodge="R")],1.9,tags=("anti_block","anti_parry")),
   C("dive",3,[A("D",1.0,50,kind="lunge")],1.4,range="far"),
   C("snap",3,[A("U",0.85,38,kind="bite")],1.2),
  ])]))
B.append(dict(id="devourer", name="The Devourer of Names", title="What the Crown Discarded", region="deep", boss=True,
 hp=1500, armor=0.1, posture=140, patience=2, adapt=1.3, idle=[0.6,1.2], weak=None, xp=3600, gold=2200,
 loot=[["w_hunger",1.0],["x_name",1.0],["a_hollow_chest",0.6]], music="final", arena="deep",
 intro="Every mind the Crown threw away, in one body. It would like, very much, to be someone.",
 rig=dict(scale=1.7,bulk=1.0,metal="#2a2230",cloth="#0e0a14",weapon="claws",eye="#d8a8ff",helm="hood",wraith=True,maw=True,cape=True,horns=True),
 punish=A("U",0.45,26,drain=True,swing=0.22,kind="thrust"),
 phases=[
  dict(at=1.0, speed=1.0, combos=[
   C("rake_l",3,[A("L",0.9,30,kind="sweep")],1.2),
   C("rake_r",3,[A("R",0.9,30,kind="sweep")],1.2),
   C("grasp",4,[A("U",1.1,30,drain=True,kind="thrust",guard=80)],1.4,tags=("anti_block",)),
   C("long_grasp",3,[A("U",2.1,34,drain=True,swing=0.22,kind="thrust",guard=80)],1.5,tags=("anti_parry","anti_block")),
   C("rakes",3,[A("L",0.85,28,kind="sweep"),A("R",0.6,28,kind="sweep"),A("U",0.75,30,drain=True,kind="thrust")],1.7,tags=("anti_dodge",)),
   C("fade",2,[A("R",0.75,26,kind="sweep")],0.45,retreat=True),
   C("swoop",3,[A("D",0.9,34,drain=True,kind="lunge")],1.3,range="far"),
  ]),
  dict(at=0.5, speed=1.12, roar="It opens. Inside it is every face it has taken. Some of them know you.", combos=[
   C("rakes4",3,[A("L",0.8,28,kind="sweep"),A("R",0.55,28,kind="sweep"),A("DL",0.55,28,kind="sweep"),A("DR",0.55,30,kind="sweep")],1.7,tags=("anti_dodge",)),
   C("grasp2",3,[A("U",1.0,30,drain=True,kind="thrust",guard=90),A("U",0.9,30,drain=True,kind="thrust",guard=90)],1.6,tags=("anti_block",)),
   C("long_grasp",3,[A("U",2.3,38,drain=True,swing=0.2,kind="thrust",guard=90)],1.5,tags=("anti_parry","anti_block")),
   C("unmake",3,[A("D",1.4,46,unblockable=True,parry=False,dodge="any",drain=True,kind="slam")],1.8,tags=("anti_block","anti_parry")),
   C("fade",2,[A("L",0.7,26,kind="sweep")],0.4,retreat=True),
   C("swoop",3,[A("D",0.85,36,drain=True,kind="lunge")],1.2,range="far"),
  ]),
  # it dies. Then it remembers a name it has not used yet.
  dict(at=0.0, revive=0.45, speed=1.25, roar="It falls, and is still. Then it says a name in a voice you know from the inside, and stands.", combos=[
   C("rakes5",3,[A("L",0.75,30,kind="sweep"),A("R",0.5,30,kind="sweep"),A("DL",0.5,30,kind="sweep"),A("DR",0.5,30,kind="sweep"),A("U",0.7,34,drain=True,kind="thrust")],1.9,tags=("anti_dodge",)),
   C("long_grasp",3,[A("U",2.5,42,drain=True,swing=0.2,kind="thrust",guard=100)],1.5,tags=("anti_parry","anti_block")),
   C("stutter",3,[A("L",0.7,28,kind="sweep"),A("U",1.5,36,drain=True,swing=0.2,kind="thrust")],1.5,tags=("anti_parry",)),
   C("unmake2",3,[A("L",1.2,44,unblockable=True,dodge="none",kind="sweep"),A("D",1.2,48,unblockable=True,parry=False,dodge="any",drain=True,kind="slam")],2.0,tags=("anti_block","anti_dodge")),
   C("fade",2,[A("R",0.65,28,kind="sweep")],0.4,retreat=True),
   C("swoop",3,[A("D",0.8,38,drain=True,kind="lunge")],1.2,range="far"),
  ])]))
# How each foe moves between blows: how fast it circles (radians/second) and how far off it likes to stand (metres).
FOOT_BY_CLS = {"Humanoid": (0.10, 0.7), "Heavy": (0.05, 0.9), "Giant": (0.035, 1.1), "Twin-Bladed": (0.34, 0.55), "Double-Weapon": (0.18, 1.0),
               "Monstrosity": (0.26, 0.9), "Soul-Eater": (0.22, 1.0)}
FOOT_BY_ID = {"ashen_sentinel": (0.07, 0.9), "hollow_executioner": (0.05, 0.8), "crimson_widow": (0.46, 0.5), "cathedral_beast": (0.24, 1.0),
              "gravewarden": (0.04, 1.3), "frostbound_king": (0.08, 1.0), "pale_huntsman": (0.36, 1.3), "forgotten_monarch": (0.20, 0.8), "devourer": (0.30, 1.1)}
# What makes each guardian a different problem, beyond its patterns (rules in DuelSim.trait_v).
TRAITS = {
 "hollow_executioner": {"marks": 3, "mark_mult": 1.7},          # three wounds are a sentence; the next blow carries it out. A perfect parry acquits
 "crimson_widow": {"dodge_open": 0.55, "parry_open": 1.35},     # she flows past a sidestep; only meeting her blade stops her
 "cathedral_beast": {"frenzy": 0.3},                            # faster as it bleeds
 "gravewarden": {"block_tax": 1.8, "parry_open": 1.25},         # too heavy to hold a shield against; slow enough to turn
 "frostbound_king": {"block_tax": 1.4, "dodge_open": 1.3},      # punishes standing still, rewards movement
 "pale_huntsman": {"dodge_open": 0.7, "frenzy": 0.15},
 "forgotten_monarch": {"marks": 4, "mark_mult": 1.5, "parry_open": 1.15},
 "devourer": {"lifesteal": 0.25, "frenzy": 0.2},
 "azhurion": {"parry_open": 0.85, "frenzy": 0.18},               # armoured: a parry buys less; it speeds up as the engine fails                # it feeds on what it takes
 # the slice's road foes each give a different opening (the Hollow Soldier and the Sentinel keep the plain rules)
 "banneret": {"parry_open": 0.8, "dodge_open": 0.9},            # light and quick: back on guard sooner than most
 "pike_sergeant": {"parry_open": 1.35, "dodge_open": 0.85},     # a long haft beaten aside is slow to bring back; a sidestep he covers
 "rampart_brute": {"parry_open": 0.9, "dodge_open": 1.35},      # the axe that misses buries itself; meeting it barely moves him
 "gate_colossus": {"parry_open": 1.25, "dodge_open": 1.25},     # slow to gather itself after anything
}
for f in B:
    if f["id"] in TRAITS:
        f["traits"] = TRAITS[f["id"]]
# Health after the poise change (defences no longer open the foe every time, so the same fight takes more exchanges):
# Sentinel 620->560, Cathedral Beast 1500->1300, Cinder Wyrm 1900->1650, Rimewyrm 1700->1500, Monarch 2800->2500,
# which puts the skilled-bot fight lengths back near where they were. The rest moved by under a quarter and were left alone.
# Poise: how much successful defending it takes to break a foe open (DuelSim POISE_*: perfect parry 45, parry 28,
# perfect dodge 22, dodge 12, timed block 18, block 6). Defaults to the old posture figure; heavy guardians carry more.
POISE = {}
# Press: how likely it is to chain straight into another string after one that did not break it (+0.1 per phase).
PRESS_BY_CLS = {"Humanoid": 0.5, "Heavy": 0.35, "Giant": 0.25, "Twin-Bladed": 0.7, "Double-Weapon": 0.6, "Monstrosity": 0.6, "Soul-Eater": 0.5}
PRESS_BY_ID = {"ashen_sentinel": 0.45, "hollow_executioner": 0.4, "crimson_widow": 0.75, "cathedral_beast": 0.6, "gravewarden": 0.3,
               "frostbound_king": 0.4, "pale_huntsman": 0.6, "forgotten_monarch": 0.6, "devourer": 0.65, "cinder_wyrm": 0.4, "rimewyrm": 0.4, "azhurion": 0.45}
for f in B:
    f["poise"] = POISE.get(f["id"], f["posture"])
    f["press"] = PRESS_BY_ID.get(f["id"], PRESS_BY_CLS.get(f.get("cls", ""), 0.5))
for f in B:
    c, k = FOOT_BY_ID.get(f["id"], FOOT_BY_CLS.get(f.get("cls", ""), (0.08, 0.7)))
    f["footwork"] = {"circle": c, "keep": k}
for f in B:
    if "cls" not in f:
        f["cls"] = "Wyrm" if f["rig"].get("kind") == "dragon" else ("Soul-Eater" if f["rig"].get("wraith") else "Guardian")
    f["hp"] = round(f["hp"] * (3.5 if f["boss"] else 2.0))
# The late roads (balance pass, tools/econ_sim.sh --generations). By the Crypt the knight's blade, armour and level have
# outgrown the figures above: a careless player ended the Gravewarden, the Frostbound King and the Monarch himself in
# about half a minute with most of their health left. Guardians of the late roads last longer and hit harder, the
# Monarch most of all; the soldiers on those roads a little. (region: [guardian hp, guardian dmg, soldier hp, soldier dmg])
LATE = {"crypt": [1.4, 1.5, 1.15, 1.2], "roost": [1.5, 1.6, 1.2, 1.25], "citadel": [1.7, 1.9, 1.25, 1.35],
        "deep": [1.8, 2.0, 1.3, 1.4], "throne": [2.0, 2.3, 1.35, 1.5]}
def _harder(a, k):
    a["dmg"] = round(a["dmg"] * k)
    a["guard"] = round(a["guard"] * k)
for f in B:
    if f["region"] in LATE:
        hp_k, dmg_k = LATE[f["region"]][0:2] if f["boss"] else LATE[f["region"]][2:4]
        f["hp"] = round(f["hp"] * hp_k)
        for ph in f["phases"]:
            for c in ph["combos"]:
                for a in c["attacks"]:
                    _harder(a, dmg_k)
        if isinstance(f.get("punish"), dict):
            _harder(f["punish"], dmg_k)
# generated dragon models, where they exist (the rig falls back to its built-in body otherwise)
DRAGON_SKIN = {"cinder_wyrm": "dragon_veyrath", "cinder_whelp": "dragon_veyrath", "rimewyrm": "dragon_skeldra", "frost_drake": "dragon_skeldra", "azhurion": "dragon_azhurion"}
for f in B:
    if f["id"] in DRAGON_SKIN and os.path.exists("assets/models/%s.glb" % DRAGON_SKIN[f["id"]]):
        f["rig"]["skin"] = "res://assets/models/%s.glb" % DRAGON_SKIN[f["id"]]
# ---------------------------------------------------------------- generational variants (docs/GENERATIONS_DATA.md)
# Additive: the 52 foes above are untouched and are Generation II's cast. A variant is an existing foe re-cast for
# another generation: `base` supplies rig, model, patterns and footwork; the numbers here are multipliers on it.
# Encounters.foe() builds one in memory when the director asks for it (as Secrets.challenger does); none of them is
# on a road's list in regions.json, and none counts toward completion.
#   hp/dmg/speed/xp/gold  multipliers on the base        phases   base phase indexes kept, or a full list of phases
#   immortal + reason     why this one may stand again   carry    the item whose model it holds
#   monarch               which of the three meetings    clash    Generation I's story-ended fight (seconds, cuts)
def _beast_phases():
    d = 16
    rake = lambda dir, w, **k: A(dir, w, d, kind="sweep", **k)
    one = [
        C("rake_l",3,[rake("L",0.9)],1.3),
        C("rake_r",3,[rake("R",0.9)],1.3),
        C("cross_rake",3,[rake("DL",0.85),rake("DR",0.6)],1.4,tags=("anti_dodge",)),
        C("worry",2,[A("U",1.0,round(d*0.8),guard=d*3,kind="thrust"),A("U",0.6,round(d*0.8),guard=d*3,kind="thrust")],1.4,tags=("anti_block",)),
        C("spring_back",3,[rake("U",0.75)],0.45,retreat=True),
        C("pounce",4,[A("D",1.0,round(d*1.3),kind="lunge",guard=d*3)],1.5,range="far"),
    ]
    two = [
        C("rake_l",2,[rake("L",0.85)],1.2),
        C("rake_r",2,[rake("R",0.85)],1.2),
        C("maul",4,[rake("L",0.85),rake("R",0.55),rake("L",0.55),A("D",0.7,round(d*1.2),kind="slam")],1.6,tags=("anti_dodge",)),
        C("uproot",3,[A("D",1.5,round(d*1.7),unblockable=True,parry=False,dodge="any",kind="slam")],1.9,tags=("anti_block","anti_parry")),
        C("gore",3,[A("U",1.05,round(d*1.4),kind="lunge",guard=d*4)],1.4,range="far",tags=("anti_block",)),
        C("antler_sweep",3,[A("R",1.1,round(d*1.2),kind="sweep"),A("L",0.6,round(d*1.2),kind="sweep")],1.5),
        C("spring_back",2,[rake("U",0.7)],0.45,retreat=True),
        C("pounce",3,[A("D",0.95,round(d*1.3),kind="lunge",guard=d*3)],1.4,range="far"),
    ]
    three = [
        C("savage",4,[rake("L",0.8),rake("R",0.45),rake("DL",0.45),rake("DR",0.45),A("D",0.6,round(d*1.3),kind="slam")],1.9,tags=("anti_dodge",)),
        C("maul",3,[rake("R",0.8),rake("L",0.5),rake("R",0.5)],1.4,tags=("anti_dodge",)),
        C("drag_down",3,[A("D",1.9,round(d*1.5),swing=0.22,kind="lunge")],1.5,range="far",tags=("anti_parry",)),
        C("trample",3,[A("D",1.2,round(d*1.3),kind="slam"),A("D",0.8,round(d*1.6),unblockable=True,parry=False,dodge="any",kind="slam")],2.0,tags=("anti_block",)),
        C("gore",3,[A("U",0.95,round(d*1.4),kind="lunge",guard=d*4)],1.3,range="far",tags=("anti_block",)),
        C("worry",2,[A("U",0.9,round(d*0.8),guard=d*3,kind="thrust"),A("U",0.5,round(d*0.8),guard=d*3,kind="thrust"),A("U",0.5,round(d*0.8),guard=d*3,kind="thrust")],1.5,tags=("anti_block",)),
    ]
    return [dict(at=1.0, speed=1.05, name="The Clearing", combos=one),
            dict(at=0.62, speed=1.1, name="Roused", roar="It puts its head down. The antlers come round like a gate swinging.", combos=two),
            dict(at=0.3, speed=1.17, name="Starved", roar="It stops circling. It has decided you are food.", combos=three)]
def _monarch_phase(i): return [f for f in B if f["id"] == "forgotten_monarch"][0]["phases"][i]["combos"]
V = [
 dict(id="royal_gatekeeper", base="throne_guard", gen=1, name="Royal Gatekeeper", title="Of the King's Own Door", boss=False,
      hp=0.31, dmg=0.333, speed=0.9, xp=0.0, gold=0.0, mortal=True, region="throne",
      intro="He was posted at the door the day the hall was finished. He has shown many wardens to the gate."),
 dict(id="royal_patrol", base="pike_sergeant", gen=1, name="Royal Patrol", title="", boss=False, hp=1.0, dmg=1.0, speed=1.0, xp=0.0, gold=0.0,
      mortal=True, region="blackwood", staged=False),
 # Generation I: a brief clash. Phase one only, blows that wound but do not kill; the story ends it, not a health bar.
 dict(id="monarch_i", base="forgotten_monarch", gen=1, monarch=1, name="The Forgotten Monarch", title="Sovereign of Vaelora", boss=True,
      hp=0.5, dmg=0.174, speed=0.92, xp=0.0, gold=0.0, phases=[0], immortal=True, reason="He does not age.", carry="w_monarch", region="throne",
      clash=dict(min_time=9.0, cuts=4, release=32.0), traits={}),
 # Generation III: the last meeting, in three named phases. Phase three is the restoration machinery: he falls and is
 # stood up again (`revive`), and feeds on what he takes (`lifesteal`). Both are weakened at run time by the inheritance
 # records the family gathered (Generations.monarch_final): the figures here are the worst case, with none.
 dict(id="monarch_iii", base="forgotten_monarch", gen=3, monarch=3, name="The Forgotten Monarch", title="The Last Defense of the Crown", boss=True,
      hp=1.7, dmg=1.2, speed=1.0, xp=1.6, gold=2.2, immortal=True, reason="The network restores him while it runs.", carry="w_monarch", region="throne",
      intro="The floor of the hall stands open. What kept him is no longer hidden under it.",
      traits={"marks": 4, "mark_mult": 1.5, "parry_open": 1.15, "lifesteal": 0.3},
      records=dict(revive=[0.6, 0.2], lifesteal=[0.3, 0.0], parry_open=[1.15, 1.45]),
      phases=[
       dict(at=1.0, speed=1.04, name="The Sovereign", combos=_monarch_phase(0)),
       dict(at=0.6, speed=1.14, name="The Ancient Crown", roar="Plates along his arms turn and lock. The crown was never the only machine he wore.",
            combos=_monarch_phase(1) + [
             C("lattice",3,[A("UL",0.85,30),A("DR",0.6,30),A("UR",0.6,30),A("DL",0.6,34)],1.8,tags=("anti_dodge",)),
             C("arc",2,[A("L",1.25,44,unblockable=True,dodge="none",kind="sweep",element="fire")],1.6,tags=("anti_block",)),
            ]),
       dict(at=0.0, revive=0.6, speed=1.2, name="The Last Defense", roar="He falls. Under the floor the engines turn over, and stand him up again.",
            combos=_monarch_phase(2) + [
             C("draw",3,[A("U",1.6,38,drain=True,swing=0.22,kind="thrust",guard=120)],1.5,tags=("anti_parry","anti_block")),
            ]),
      ]),
 # Generation III guardians: what stands in a post whose first keeper is gone.
 dict(id="awakened_beast", base="maulbeast", gen=3, name="The Awakened Beast", title="What the Blackwood Kept Asleep", boss=True,
      hp=36.0, dmg=4.0, speed=1.1, xp=13.0, gold=15.0, mortal=True, region="blackwood", traits={"frenzy": 0.25},
      replaces="hollow_executioner", reason="The Executioner's block stood empty for twenty-four years. Something older took the clearing.",
      rig=dict(scale=1.45), intro="The stumps have been pulled up like teeth. Whatever did it is still hungry.",
      # its own fight, not the Maulbeast's with bigger numbers (figures are in the Maulbeast's units; hp/dmg above scale
      # them). One: a wary animal that rakes and springs away. Two: roused, it uses its weight (the ground blow that
      # cannot be blocked, the antlers from range). Three: starving, it stops giving ground and throws long flurries
      # with one slow, held pounce among them to catch a parry thrown early.
      phases=_beast_phases()),
 dict(id="laboratory_guardian", base="gate_colossus", gen=3, name="The Laboratory Guardian", title="Bolted Into Its Post", boss=True,
      hp=27.0, dmg=5.2, speed=1.0, xp=13.0, gold=14.0, mortal=True, region="cathedral", traits={"block_tax": 1.5, "parry_open": 1.2},
      replaces="cathedral_beast", reason="The Beast's fall uncovered the lower door. This was behind it.",
      rig=dict(metal="#7f8a8c", cloth="#1c2a2e", eye="#9fe8ff"), intro="A door under the crossing, and the thing that was built to stand in it."),
 dict(id="white_brood", base="frost_drake", gen=3, name="The White Brood", title="Skeldra's Get", boss=True,
      hp=13.0, dmg=2.0, speed=1.05, xp=6.0, gold=7.0, mortal=True, region="citadel", traits={"frenzy": 0.15},
      replaces="rimewyrm", reason="Skeldra died in the pit. What she left there grew."),
]
for v in V:
    assert v["base"] in [f["id"] for f in B], v["id"]
    assert v["id"] not in [f["id"] for f in B], v["id"]
    assert v.get("immortal") or v.get("mortal"), v["id"]
# Clip-led warnings (docs/ANIMATION_AUDIT.md, section 9). A foe's attack now plays its clip's own wind-up at the clip's
# pace and only then waits; where a warning was far longer than the wind-up of the longest clip owned for that cut, it
# is brought nearer to it here. The value before stays in "windup0", which `--oldtiming` plays (Db restores it).
# Measured with: pose_review --foe=<id> --timing. (foe, string, index) -> seconds.
LED = {
    ("gate_colossus", "fell_l", 0): 1.15,      # th_cut_r2: 0.62 s of wind-up at a giant's pace; was 1.4 (0.68 s held)
    ("gate_colossus", "fell_fell", 0): 1.15,   # the same cut opening the pair; was 1.35
    ("rampart_brute", "haul_r", 0): 1.0,       # ss_cut_l: 0.65 s of wind-up; was 1.2 (the left haul's clip fills its 1.2)
}
_led_done = set()
for f in B:
    for ph in f["phases"]:
        for c in ph["combos"]:
            for i, a in enumerate(c["attacks"]):
                k = (f["id"], c["id"], i)
                if k in LED:
                    a["windup0"] = a["windup"]
                    a["windup"] = LED[k]
                    _led_done.add(k)
assert _led_done == set(LED), set(LED) - _led_done
# ---------------------------------------------------------------- behaviour profiles (in testing: `--newfoes`)
# Each Chapter I foe's own way of fighting, as data. Stored beside the foe as `profile`; FoeProfile.apply lays it over
# the foe only when profiles are switched on, so Phone Test 03 plays every foe exactly as above. The rules that read the
# keys are in DuelSim (prof): press, idle, patience, punish, armor, adapt {block, dodge, parry}, greed (+ greed_punish),
# wind {strings, rest}, reach + stop_thrust, poise_from {parried, dodged, blocked, cut}, poise_regen, break_time; on an attack
# `feint` (seconds before the blow it is broken off); on a string `reach` (a blow from full length: met, it leaves you
# inside; taken, you are held off); on a phase `quiet` (a lesser foe's change of temper, no pause) and any key above.
# Warnings are written against the owned clips at the foe's pace (revised timing; tests.gd t_profile_clips measures
# them on the rig): every wind-up is shown whole, holds are short except where the hold is the point (a delayed blow).
# Health: never above the Phone Test 03 figure, armour included (owner: difficulty from skill, not health bars).
def Cx(id, w, attacks, recover=1.2, tags=("basic",), range="near", retreat=False, gap=0.15, **k):
    c = C(id, w, attacks, recover, tags, range, retreat, gap)
    c.update(k)
    return c
PT03_HP = {f["id"]: f["hp"] for f in B}
PROFILES = {}
# Hollow Soldier: the drilled man of the line. Quick pairs from both sides, pressed one after another, until he has to
# stop and breathe. Below a third he stops pacing himself: longer strings, shorter breaths.
PROFILES["hollow_soldier"] = dict(
    temper="Drilled and quick: presses with fast pairs from both sides, then has to stop for breath.",
    teaches="Hold your guard through the pair; his guard is hard to break. When he stops for breath, cut.",
    counter="wind",
    hp=420, poise=130, break_time=2.0, press=0.7, idle=[0.45, 0.85], patience=3,
    adapt={"block": 0.3, "dodge": 0.9, "parry": 0.9},
    wind={"strings": 2, "rest": 1.8},
    punish=A("D", 0.55, 12, swing=0.25),
    footwork={"circle": 0.12, "keep": 0.6},
    phases=[
        dict(at=1.0, speed=1.0, name="On the Line", combos=[
            C("pair_lr", 3, [A("L", 0.72, 12), A("R", 0.42, 12)], 1.1, gap=0.12),
            C("pair_rl", 3, [A("R", 0.62, 12), A("L", 0.55, 12)], 1.1, tags=("anti_dodge",), gap=0.12),
            C("low_pair", 2, [A("DL", 0.75, 12), A("DR", 0.58, 12)], 1.2, tags=("anti_dodge",), gap=0.12),
            C("drop_chop", 2, [A("D", 0.85, 16, kind="slam")], 1.4),
            C("jab", 1, [A("U", 0.7, 9, kind="thrust", guard=36)], 1.0, tags=("anti_block",)),
            C("held_cut", 1, [A("L", 1.15, 15)], 1.4, tags=("anti_parry",)),
        ]),
        dict(at=0.35, quiet=True, speed=1.05, name="Desperate", press=0.85, wind={"strings": 3, "rest": 1.8}, combos=[
            C("pair_lr", 3, [A("L", 0.68, 12), A("R", 0.42, 12)], 1.0, gap=0.12),
            C("pair_rl", 2, [A("R", 0.6, 12), A("L", 0.57, 12)], 1.0, tags=("anti_dodge",), gap=0.12),
            C("three_step", 3, [A("L", 0.68, 12), A("R", 0.42, 12), A("D", 0.45, 15, kind="slam")], 1.3, tags=("anti_dodge",), gap=0.12),
            C("overreach", 2, [A("DR", 0.95, 17)], 1.5),
        ]),
    ])
# Banneret: fights from behind the shield. Measured single cuts, baits that are pulled back and come from the other side,
# a shield pushed into your guard. Two cuts in an ordinary opening are his to give; a third he turns on the shield and
# answers with the rim. Parries skid off the board; a timed block against his heavy cuts rocks him.
PROFILES["banneret"] = dict(
    temper="Patient behind the shield: baits a parry, then punishes greed with the rim of the board.",
    teaches="Take two cuts and guard again. Parry late, not early: his first cut is often a bait. Timed blocks shake him.",
    counter="greed",
    hp=380, poise=90, break_time=2.0, press=0.3, idle=[0.8, 1.3], patience=2,
    adapt={"block": 0.6, "dodge": 0.6, "parry": 1.4},
    greed=2,
    greed_punish=A("U", 0.6, 12, kind="thrust", parry=False, dodge="any", guard=40, swing=0.22),
    punish=A("U", 0.6, 12, kind="thrust", parry=False, dodge="any", guard=40, swing=0.22),
    poise_from={"parried": 0.6, "blocked": 1.6, "dodged": 1.0},
    traits={"parry_open": 0.8, "dodge_open": 0.9},
    rig={"shield": {"model": "res://assets/models/s_garrison.glb", "color": "#5a1616"}},
    phases=[
        dict(at=1.0, speed=1.0, name="Behind the Board", combos=[
            C("measured", 3, [A("R", 0.8, 13)], 1.3),
            C("edge_over", 2, [A("DR", 0.85, 14)], 1.3),
            C("bait", 3, [A("L", 0.8, 12, feint=0.22), A("R", 0.45, 14)], 1.3, tags=("anti_parry",), gap=0.12),
            C("bait_low", 2, [A("D", 0.9, 12, kind="slam", feint=0.22), A("DL", 0.5, 14)], 1.3, tags=("anti_parry",), gap=0.12),
            C("board_push", 2, [A("U", 0.75, 8, kind="thrust", guard=45, parry=False, dodge="any")], 1.1, tags=("anti_block",)),
            C("covered_step", 1, [A("L", 0.7, 12)], 0.5, retreat=True),
        ]),
    ])
# Pike Sergeant: the haft is longer than your blade. He steps back out to its length whenever he can and thrusts from
# there; walk onto the set point and it meets you. Sidestep a thrust from full length and you are inside, where the pike
# is slow (a parried haft is slow to bring back). Inside, he shoves you off and steps out again.
PROFILES["pike_sergeant"] = dict(
    temper="Keeps his distance: thrusts from the pike's full length, and meets anyone who walks onto it.",
    teaches="Don't walk onto the pike. Let him thrust, step aside, and you are inside his reach.",
    counter="reach",
    hp=480, poise=90, break_time=2.0, press=0.3, idle=[0.7, 1.2], patience=3,
    adapt={"block": 0.5, "dodge": 1.2, "parry": 0.7},
    reach=0.55,
    stop_thrust=A("U", 0.7, 13, kind="thrust", parry=False, dodge="any", swing=0.22),
    poise_from={"parried": 1.2, "blocked": 0.6, "dodged": 1.0},
    traits={"parry_open": 1.35, "dodge_open": 1.1},
    phases=[
        dict(at=1.0, speed=1.0, name="At the Pike's Length", combos=[
            Cx("long_thrust", 3, [A("U", 0.95, 14, kind="thrust")], 1.2, range="far", reach=True),
            Cx("twin_thrust", 2, [A("U", 0.85, 11, kind="thrust"), A("U", 0.5, 12, kind="thrust")], 1.3, tags=("anti_dodge",), range="far", reach=True),
            Cx("set_pike", 2, [A("U", 1.6, 16, kind="thrust", swing=0.2)], 1.3, tags=("anti_parry",), range="far", reach=True),
            Cx("reach_sweep", 2, [A("R", 0.95, 12, kind="sweep")], 1.2, range="far", reach=True),
            C("haft_shove", 3, [A("U", 0.6, 7, kind="thrust", guard=34)], 0.5, tags=("anti_block",), retreat=True),
            C("butt_chop", 2, [A("D", 0.8, 13, kind="slam")], 1.3),
            C("turn_haft", 2, [A("L", 0.75, 11), A("DL", 0.5, 11)], 1.3, tags=("anti_dodge",), gap=0.12),
        ]),
    ])
# Rampart Brute: slow, committed hauls behind heavy plate. A parry barely moves him and a block costs you more than him;
# a haul that meets air buries the axe and leaves him wide open. Below two fifths the plate splits: no armour, and he
# swings wild, with one blow no shield will hold.
PROFILES["rampart_brute"] = dict(
    temper="Armoured and committed: every haul is slow and heavy, and he will not be turned by a blade or a board.",
    teaches="Never hold his haul on the shield, and parrying barely moves him. Step aside: the axe buries itself and he stands open.",
    counter="dodge",
    hp=600, armor=0.15, poise=120, break_time=2.4, poise_regen=1.0, press=0.15, idle=[1.1, 1.8], patience=4,
    adapt={"block": 1.2, "dodge": 0.3, "parry": 0.6},
    poise_from={"parried": 0.4, "blocked": 0.0, "dodged": 1.8},
    traits={"parry_open": 0.7, "dodge_open": 1.6, "block_tax": 1.4},
    phases=[
        dict(at=1.0, speed=1.0, name="Behind the Plate", combos=[
            C("haul_left", 3, [A("L", 1.1, 20)], 1.8),
            C("haul_right", 3, [A("R", 0.95, 20)], 1.8),
            C("overhaul", 2, [A("D", 1.45, 26, kind="slam", swing=0.26)], 2.0, tags=("anti_parry",)),
            C("return_haul", 2, [A("L", 1.05, 18), A("R", 0.75, 20)], 2.0, tags=("anti_dodge",), gap=0.2),
            C("shoulder", 2, [A("U", 0.8, 10, kind="thrust", guard=60, parry=False, dodge="any")], 1.3, tags=("anti_block", "anti_parry")),
        ]),
        dict(at=0.4, quiet=True, speed=1.08, name="Plate Split", armor=0.0, press=0.4,
             poise_from={"parried": 1.0, "blocked": 0.3, "dodged": 1.5}, combos=[
            C("haul_left", 2, [A("L", 1.0, 20)], 1.6),
            C("haul_right", 2, [A("R", 0.9, 20)], 1.6),
            C("wild_three", 3, [A("L", 1.0, 18), A("R", 0.7, 18), A("D", 0.9, 22, kind="slam")], 2.0, tags=("anti_dodge",), gap=0.2),
            C("splitter", 2, [A("D", 1.35, 28, kind="slam", unblockable=True, parry=False, dodge="any")], 1.9, tags=("anti_block", "anti_parry")),
        ]),
    ])
# Gate Colossus: holds the gate by covering it. Its sweeps cross the whole front, so stepping aside does not clear them:
# they are met on the shield or the blade. The slam and the grab cannot be held at all: those you step from. A held
# hammer waits for an early parry.
PROFILES["gate_colossus"] = dict(
    temper="Controls the whole gateway: sweeps that cover both sides, a slam that shakes the ground, a grab.",
    teaches="His sweeps cover both sides: meet them on the shield or the blade. Step only from the slam and the grab.",
    counter="guard",
    hp=900, poise=150, break_time=2.6, press=0.2, idle=[1.2, 2.0], patience=4,
    adapt={"block": 0.6, "dodge": 1.2, "parry": 0.6},
    poise_from={"parried": 1.3, "blocked": 0.6, "dodged": 1.2},
    traits={"parry_open": 1.25, "dodge_open": 1.4},
    phases=[
        dict(at=1.0, speed=1.0, name="The Gateway", combos=[
            C("reap_left", 3, [A("L", 1.25, 24, kind="sweep", swing=0.36, dodge="none")], 1.9),
            C("reap_right", 3, [A("R", 1.3, 24, kind="sweep", swing=0.36, dodge="none")], 1.9),
            C("gate_sweep", 2, [A("L", 1.2, 20, kind="sweep", swing=0.36, dodge="none", parry=False),
                                A("R", 1.0, 20, kind="sweep", swing=0.36, dodge="none", parry=False)], 2.2, tags=("anti_dodge", "anti_parry"), gap=0.2),
            C("ground_hammer", 2, [A("D", 1.5, 30, kind="slam", swing=0.36, unblockable=True, parry=False, dodge="any")], 2.0, tags=("anti_block", "anti_parry")),
            C("sweep_and_slam", 2, [A("R", 1.25, 22, kind="sweep", swing=0.36, dodge="none"),
                                    A("D", 0.85, 26, kind="slam", swing=0.36, unblockable=True, parry=False, dodge="any")], 2.2, tags=("anti_dodge",), gap=0.2),
            C("gate_grab", 2, [A("U", 1.3, 22, kind="thrust", unblockable=True, parry=False, dodge="L")], 1.9, tags=("anti_block", "anti_parry")),
            C("held_hammer", 1, [A("D", 2.1, 30, kind="slam", swing=0.28)], 2.0, tags=("anti_parry",)),
        ]),
    ])
# Ashen Sentinel: three orders of the gate drill, each its own fight. The Drill: formal and patient, he holds the line
# from the greatsword's length and gives ground to keep it. The Embers: he presses, feints the overhead and charges from
# range. The Last Order: he gives no ground and will not be fed on, every string the drill at full speed.
PROFILES["ashen_sentinel"] = dict(
    temper="A gate sergeant still running the drill: formal, then burning, then the last order with no ground given.",
    teaches="The Drill: parry the sweeps, step off the thrust. The Embers: wait out the pulled overhead. The Last Order: three cuts, then guard.",
    counter="phases",
    hp=1960, armor=0.1, poise=100, press=0.35, idle=[1.0, 1.7], patience=3,
    adapt={"block": 0.5, "dodge": 0.5, "parry": 0.5},
    phases=[
        dict(at=1.0, speed=1.0, name="The Drill", press=0.35, reach=0.3, combos=[
            C("drill_sweep_l", 3, [A("L", 1.2, 20)], 1.5),
            C("drill_sweep_r", 3, [A("R", 1.2, 20)], 1.5),
            C("drill_overhead", 2, [A("D", 1.4, 28, swing=0.34, kind="slam")], 1.8),
            C("drill_cross", 2, [A("DL", 1.1, 20), A("DR", 0.85, 20)], 1.6, tags=("anti_dodge",)),
            Cx("gate_thrust", 3, [A("U", 1.0, 22, swing=0.22, kind="lunge")], 1.4, range="far", reach=True),
            C("give_ground", 2, [A("R", 1.0, 18, kind="sweep")], 0.6, retreat=True),
            C("watch_change", 2, [A("L", 1.2, 16, kind="sweep", parry=False), A("U", 0.95, 22, swing=0.22, kind="lunge", unblockable=True, parry=False, dodge="R")], 1.6, tags=("anti_block",)),
        ]),
        dict(at=0.5, speed=1.08, name="The Embers", press=0.55, roar="The Sentinel's armour splits. Embers pour from the seams.", combos=[
            Cx("ember_charge", 3, [A("D", 1.1, 30, kind="lunge", element="fire")], 1.6, range="far", reach=True),
            C("ember_retreat", 2, [A("L", 0.95, 20, kind="sweep", element="fire")], 0.6, retreat=True),
            C("ember_sweep", 3, [A("R", 1.15, 22, element="fire")], 1.4),
            C("ember_feint", 3, [A("D", 1.3, 28, kind="slam", swing=0.34, feint=0.22), A("L", 0.75, 22, element="fire")], 1.7, tags=("anti_parry",)),
            C("smoulder", 2, [A("D", 2.0, 34, swing=0.26, kind="slam")], 1.9, tags=("anti_parry",)),
            C("cinder_wave", 1, [A("L", 1.5, 30, unblockable=True, dodge="none", kind="sweep", element="fire")], 1.8, tags=("anti_block", "anti_dodge")),
            C("bar_the_way", 2, [A("U", 1.0, 22, swing=0.22, kind="lunge", unblockable=True, parry=False, dodge="R"), A("DL", 0.9, 24)], 1.7, tags=("anti_block",)),
            C("pommel", 2, [A("U", 1.0, 16, guard=75, kind="thrust")], 1.3, tags=("anti_block",)),
        ]),
        dict(at=0.22, speed=1.16, name="The Last Order", press=0.75, greed=3, poise_from={"parried": 1.3},
             roar="He plants the blade and speaks the oath of the gate one last time.", combos=[
            C("final_watch", 3, [A("L", 1.05, 22), A("R", 0.8, 22), A("DL", 0.8, 24), A("D", 0.95, 34, kind="slam", element="fire")], 2.3, tags=("anti_dodge",)),
            C("last_drill", 3, [A("L", 1.05, 20, kind="sweep", parry=False, dodge="none"), A("U", 0.85, 26, swing=0.22, kind="lunge", unblockable=True, parry=False, dodge="R"),
                                A("D", 0.95, 34, swing=0.34, kind="slam", dodge="none", element="fire")], 2.1, tags=("anti_dodge",)),
            C("planted_feint", 2, [A("L", 1.1, 22, kind="sweep", feint=0.22), A("R", 0.75, 24, kind="sweep")], 1.8, tags=("anti_parry",)),
            C("oath", 1, [A("D", 1.7, 40, unblockable=True, kind="slam", element="fire")], 2.2, tags=("anti_block",)),
            C("last_delay", 2, [A("D", 2.0, 38, swing=0.26, kind="slam")], 1.9, tags=("anti_parry",)),
            C("hilt_strike", 2, [A("U", 0.9, 18, guard=80, kind="thrust")], 1.3, tags=("anti_block",)),
        ]),
    ])
for _id, _p in PROFILES.items():
    _f = [f for f in B if f["id"] == _id][0]
    # raw health and health behind armour, each no higher than Phone Test 03's
    assert _p["hp"] <= PT03_HP[_id] and _p["hp"] / (1.0 - _p.get("armor", _f["armor"])) <= PT03_HP[_id] / (1.0 - _f["armor"]) + 0.5, _id
    for _ph in _p["phases"]:
        for _c in _ph["combos"]:
            assert not _c["attacks"][-1].get("feint"), (_id, _c["id"])
    _f["profile"] = _p
json.dump({"bosses": B, "variants": V}, open("data/bosses.json","w"), indent=1)
print(len(B), "foes,", len(V), "generational variants")
