shader_type spatial;
render_mode cull_disabled, diffuse_burley;
uniform sampler2D avatar_albedo : source_color;
uniform sampler2D fibers : filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec4 avatar_shirt : source_color;
// Indices follow PlayerClothing.STYLES.
uniform int cut;
uniform int pattern;
uniform sampler2D graphic : source_color, filter_linear_mipmap, repeat_disable;
const int SUIT=10, DOWN=11, LONG_DOWN=12, SHELL=13, HOODIE=14, WOOL=15, POLO=16;
const int DENIM=17, JOGGER=18, SLACKS=19, OXFORD=20;

uniform float hide_skin = 0.0;

// Filter narrow details at street-camera distances.
float band(float d, float radius, float aa) {
	return 1.0-smoothstep(max(0.0,radius-aa),radius+aa,abs(d));
}
float thread(float t) {
	return cos(6.283185*t)*(1.0-smoothstep(.20,.48,fwidth(t)));
}
float crease(float t) {
	return exp(-t*t)-.47*exp(-.36*(t-1.7)*(t-1.7));
}
float nap(vec2 p) {
	return texture(fibers,p).r-.5;
}

void fragment() {
	vec3 base = texture(avatar_albedo,UV).rgb;
	float x = abs(UV2.x);
	float y = UV2.y;
	float z = COLOR.r-.5;
	int piece = int(round(COLOR.b*255.));
	bool upper = cut<=5 || (cut>=SUIT && cut<=POLO);
	bool pants = cut==6 || cut==7 || (cut>=DENIM && cut<=SLACKS);
	bool padded = cut>=DOWN && cut<=SHELL;
	bool knit = cut==3 || cut==WOOL;
	bool jeans = cut==6 || cut==DENIM;
	bool fleece = cut==HOODIE || cut==JOGGER;
	bool tailored = cut==SUIT || cut==SLACKS;
	bool short_arm = cut==1 || cut==POLO;
	bool panel = piece==1;
	bool sleeve = piece==4;
	bool skin = piece==0 && short_arm && x>.36;
	if (hide_skin > 0.5 && skin) {
		discard;
	}
	float aa = clamp(length(fwidth(VERTEX))*.36,.0006,.012);
	float edge = UV.x*.53;
	float hem = UV.y;
	float side = sign(UV2.x);
	// Pattern coordinates in metres. Knit columns run down the arm.
	vec2 p = panel ? vec2(side*edge,y) : vec2(UV2.x+z*.4,y);
	if (sleeve) p = vec2(UV.x*.32,-x);
	if (!upper && !pants) p = vec2(UV2.x,z);
	float fine = nap(p*1.54);
	float cloud = nap(p*.145);
	float slub = nap(p*vec2(.54,1.9));
	// Yarn follows the grain. Vary its spacing slightly as the fabric stretches.
	float warp = nap(p*vec2(.094,.035));
	float weft = nap(p*vec2(.028,.13));
	vec2 grain = p + vec2(warp,weft)*.002;
	float yarn = thread(grain.x*225.)*.55+thread(grain.y*260.)*.45;
	float weave = .029;
	vec3 cloth = avatar_shirt.rgb;
	float rough = .86;
	float spec = .20;
	float fuzz = .12;
	if (knit) {
		float loop = thread(grain.y*155.);
		yarn = thread(grain.x*122.+.17*loop)*(.71+.29*loop)+.27*loop;
		weave = .074;
		rough = .94;
		fuzz = .26;
	} else if (jeans || tailored) {
		vec2 twill = vec2(grain.x-.65*grain.y,grain.y+.65*grain.x);
		yarn = jeans ? 2.*nap(twill*vec2(1.36,.38)) : thread(twill.x*216.);
		weave = jeans ? .055 : .035;
		rough = jeans ? .84 : .73;
		spec = jeans ? .21 : .28;
	} else if (cut==4 || fleece) {
		rough = .92;
		fuzz = cut==4 ? .31 : .22;
	} else if (cut==5 || cut==POLO) {
		rough = cut==5 ? .71 : .81;
		spec = .25;
		yarn = thread(grain.x*174.)*thread(grain.y*145.);
		weave = cut==POLO ? .085 : .04;
	} else if (padded || cut==2) {
		rough = cut==SHELL ? .62 : (padded ? .56 : .68);
		spec = padded ? .34 : .29;
		fuzz = .024;
	}
	if (cut==5 && (pattern==3 || pattern==4)) {
		vec2 cell = p*vec2(28.,26.);
		vec2 d = abs(fract(cell+.5)-.5);
		vec2 fw = clamp(fwidth(cell)*.45,vec2(.01),vec2(.45));
		vec2 stripe = vec2(band(d.x,.065,fw.x),band(d.y,.065,fw.y));
		vec3 ink = cloth.r>.5 ? vec3(.069,.142,.254) : vec3(.036,.069,.115);
		if (pattern==3) cloth = mix(cloth,ink,.83*stripe.x);
		else {
			vec2 bars = 1.-smoothstep(vec2(.205)-fw,vec2(.205)+fw,d);
			cloth = mix(cloth,ink,.38*(bars.x+bars.y));
			cloth = mix(cloth,vec3(.48,.145,.083),.46*max(stripe.x,stripe.y));
		}
	}
	float fold = 0.;
	float relief = 0.;
	float shade = 1.;
	float seam = 0.;
	float button = 0.;
	float button_light = 0.;
	if (panel) {
		float front = smoothstep(.025,.08,z);
		float waist = hem+.014*sin(p.x*12.);
		float pull = edge+.012*cloud;
		float tension = smoothstep(.025,.16,edge);
		// Compression at the waist and diagonal folds from the underarm.
		fold = crease((y-1.32+.56*pull+.017*side)/.017)*tension
			+.65*crease((y-1.24+.42*pull-.013*side)/.012)*tension;
		if (cut==4) {
			fold *= .42;
			fold += (1.-smoothstep(.02,.45,hem))*(.9*crease((pull-.102-.06*hem)/.019)
				+.56*crease((pull-.213+.13*hem)/.025));
		} else {
			fold += .72*crease((waist-.086-.032*sin(22.*p.x+.6))/.017)*band(p.x+.055,.045,.129)
				+.66*crease((waist-.164+.29*p.x+.009*sin(p.x*34.))/.014)*band(p.x-.095,.05,.134);
		}
		// Slack hangs below the shoulder and gathers above the waistband.
		float drape = edge+.018*sin(10.*y+side)+.008*warp;
		float loose = tailored || cut==4 ? .45 : 1.;
		fold += loose*(.64*crease((drape-.136+.14*(y-1.28))/.012)*band(y-1.29,.043,.16)
			+.46*crease((drape-.062-.19*hem)/.009)*band(hem-.08,.025,.115)
			+.73*crease((y-1.383+.36*edge+.012*side+.011*cloud)/.009)*band(edge-.172,.026,.084));
		shade *= 1.-.19*band(edge-.25,.08,.095);
		seam = band(hem-.009,.0014,aa);
		if (padded) {
			float zip = band(x,.012,aa)*front;
			cloth = mix(cloth,vec3(.014,.018,.022),zip);
			float teeth = max(band(x,.002,aa),band(x,.007,aa)*band(y-1.43,.02,aa))*front;
			cloth = mix(cloth,vec3(.32,.33,.35),teeth);
			float end = cut==DOWN ? .435 : (cut==SHELL ? .49 : .736);
			float q = (hem-.05)/end*(cut==LONG_DOWN ? 8. : 5.);
			if (hem>.042 && y<1.47 && cut!=SHELL) {
				float d = abs(fract(q+.5+.035*cloud)-.5);
				// Short puckers where the quilting thread compresses the shell.
				relief += .0015*warp*(1.-smoothstep(.02,.28,d));
				shade *= .72+.28*smoothstep(.0,.34,d);
				seam += band(d,.021,aa*10.);
			}
			if (cut==SHELL) {
				cloth *= mix(1.,.38,smoothstep(1.36,1.366,y+.22*x));
				seam += band(x-.086,.005,aa)*band(y-1.293,.061,aa)*step(.0,UV2.x)*front;
			}
			seam += 1.65*band(x-.096-(hem-.17)*.38,.006,aa)*band(hem-.17,.067,aa)*front;
			fold *= .45;
		} else if (cut==HOODIE || cut==WOOL) {
			if (hem<.044) shade *= .73+.06*thread(edge*148.);
			seam += band(hem-.044,.002,aa);
			if (cut==HOODIE && front>.5 && (pattern==1 || pattern==2)) {
				vec2 uv = vec2(.5+UV2.x/.215,.5-(y-1.324)/.083);
				vec4 print_color = texture(graphic,uv);
				cloth = mix(cloth,print_color.rgb,print_color.a);
			}
		} else if (cut==5 || cut==POLO) {
			float placket = front*(cut==5 ? 1. : smoothstep(1.32,1.33,y));
			seam += band(x-.014,.0015,aa)*placket;
			button = band(length(vec2(x,mod(y,.073)-.036)),.0055,aa)*placket;
			button_light = .9;
			fold *= .7;
		} else if (cut==1) {
			float collar = y-1.485-.29*edge;
			shade *= 1.-.36*smoothstep(-.002,.003,collar);
			seam += band(collar,.002,aa);
		} else if (cut==2) {
			float rib = max(1.-smoothstep(.036,.04,hem),smoothstep(1.478,1.486,y));
			shade *= 1.-rib*(.27+.052*thread(edge*186.));
			seam += band(hem-.04,.002,aa);
			float zip = band(x,.011,aa)*front;
			float metal = max(band(edge,.0026,aa),band(edge,.008,aa)*band(y-1.441,.016,aa))*front;
			shade *= 1.-.6*zip*(1.-metal);
			cloth = mix(cloth,vec3(.46,.42,.34),metal);
			rough -= .32*metal;
			float pocket = band(x-.088,.046,aa)*front;
			seam += pocket*band(y-1.345,.003,aa)*1.6;
			relief += pocket*band(y-1.33,.014,aa)*.002;
			seam += front*band(y-1.405+.12*x,.0014,aa);
		} else if (cut==3) {
			float rib = max(1.-smoothstep(.023,.027,edge),1.-smoothstep(.039,.043,hem));
			shade *= 1.-rib*(.24+.08*thread(edge*155.));
			seam += band(edge-.025,.0016,aa)+band(hem-.041,.0016,aa);
			relief += .002*rib;
			vec2 d = vec2(edge-.012,mod(hem,.074)-.037);
			button = band(length(d),.0085,aa)*step(0.,side)*step(y,1.30);
			button_light = clamp(.46+d.y*48.-d.x*23.,0.,1.);
		} else {
			// A rolled lapel with a notched collar and a shadow under its edge.
			float notch = y-1.436-edge*.44;
			float width = min(.061,max(0.,(y-1.245)*.36))-.019*band(notch,.003,.011);
			float lapel = (1.-smoothstep(width-aa,width+aa,edge))*smoothstep(1.245,1.27,y);
			shade *= 1.-.17*lapel-.21*band(edge-width-.003,.002,.006)*step(1.27,y);
			relief += lapel*(.003+.004*sin(edge*49.));
			seam += lapel*(band(notch,.002,aa)+.5*band(edge-width+.005,.001,aa));
			seam += front*band(x,.002,aa)*step(y,1.26);
			float flap = front*band(x-.113,.045,aa);
			float lip = y-1.055+.23*x;
			relief += .003*flap*band(lip,.013,.003);
			seam += flap*(1.5*band(lip+.013,.003,aa)+.55*band(lip-.013,.001,aa));
			shade *= 1.-.13*flap*band(lip,.013,aa);
			vec2 d = vec2(cut==SUIT ? x-.015 : x-.051,mod(y-.945,.096)-.048);
			if (cut==SUIT && (UV2.x<0. || y>1.19)) d.x=1.;
			button = front*band(length(d),.010,aa)*step(.95,y)*step(y,1.245);
			button_light = clamp(.38+d.y*42.-side*d.x*25.,0.,1.);
			shade *= 1.-.42*front*band(length(d+vec2(0.,.003)),.012,aa)*step(.95,y)*step(y,1.245);
		}
	} else if (piece==2 || piece==3) {
		shade = piece==2 ? .32 : .62;
		rough = .76;
	} else if (piece>=5) {
		shade = .92;
		if (piece==5 || piece==10) {
			shade *= .81+.09*thread(UV.x*104.);
			if (cut==5 || cut==POLO) shade = .98-.13*UV.x;
		}
		if (piece==6) {
			shade = .73+.32*sin(UV.x*3.14);
			seam = band(UV.x-.72,.018,aa*13.);
			rough = cut==SUIT ? .5 : .85;
		}
		if (piece==7) cloth = vec3(.79,.77,.71);
		if (piece==9) {
			cloth = vec3(.135,.018,.034);
			rough = .42;
			shade *= 1.-.26*band(mod(y+.66*UV2.x,.028)-.014,.002,aa);
		}
		if (piece==11) cloth = vec3(.87,.91,.96);
		if (piece==10) seam += .72*band(UV.x,.009,aa);
		if (piece==8) {
			shade = .88;
			seam = band(UV.x-.96,.013,aa*8.)+band(y-1.153,.0015,aa);
		}
	} else if (upper) {
		if (sleeve) {
			float cuff = UV.y;
			float bend = x-.434+z*.55+(y-1.47)*.6;
			fold = crease(bend/.014)+.83*crease((bend-.046+z*.65)/.012)
				+.7*crease((cuff-.066+.32*z)/.013);
			fold += .69*crease((cuff-.102+.46*z+.012*cloud)/.008)
				+.56*crease((bend+.031-.37*z+.014*cloud)/.008);
			float trim = short_arm ? .022 : .034;
			if (cut==SUIT || cut==4 || cut==5) {
				trim = .002;
				if (cut!=5) {
					vec2 d = vec2(mod(cuff,.017)-.0085,z+.042);
					button = band(length(d),.005,aa)*band(cuff-.042,.027,aa);
					button_light = .47;
				}
			}
			if (padded) {
				float q = (x-.26)*4./.368;
				if (x>.26 && x<.628 && cut!=SHELL) {
					float d = abs(fract(q+.5)-.5);
					shade *= .72+.28*smoothstep(.0,.34,d);
					seam += band(d,.024,aa*12.);
				}
				if (cut==SHELL && x<.306) cloth *= .4;
			}
			shade *= 1.-.29*(1.-smoothstep(trim-.002,trim+.002,cuff));
			seam += band(cuff-trim,.002,aa);
			shade *= 1.-.09*band(x-.303,.02,.058);
			if (cut==3) yarn *= .68;
			if (cut==4 || cut==SUIT) fold *= .52;
			if (cut==1) fold *= .48;
		} else if (cut==3 || cut==4 || cut==SUIT) {
			if (x<.036+max(y-1.26,0.)*.27 && z>.044) {
				cloth = vec3(.72,.694,.628);
				if (cut==SUIT) {
					cloth = vec3(.88,.90,.95);
					if (x<.011 && y<1.49) cloth=vec3(.114,.028,.035);
				}
				yarn = 0.;
				shade = .87+.09*base.r-.29*smoothstep(.015,.096,x);
				fold = .45*crease((y-1.36+x*.6)/.021);
			}
		} else if (cut==5) {
			seam = band(x-.009,.0015,aa)*step(.06,z);
			button = band(length(vec2(x,mod(y,.077)-.038)),.005,aa)*step(.06,z);
			button_light = .9;
			fold = crease((y-1.13-.2*x)/.014);
		}
	} else if (pants) {
		float knee = y-.52+.023*cloud+.16*z+.012*side+.12*(x-.08);
		float ankle = y-.168+.014*cloud+.23*z;
		fold = .83*crease(knee/.018)+.64*crease((knee-.066+.33*x)/.014)
			+crease(ankle/.014)+.78*crease((ankle-.072+.24*x)/.013)
			+.74*crease((y-.86-.46*x)/.02);
		shade = .81+.15*smoothstep(.01,.096,x)+.12*base.r;
		shade *= 1.-.25*smoothstep(.93,1.065,y);
		if (cut==6 || cut==DENIM) {
			float fly = band(UV2.x-.016,.0015,aa)*band(y-.982,.069,aa)*step(.123,z);
			fly += band(x,.0018,aa)*band(y-.981,.074,aa)*step(.123,z);
			seam += fly+.65*band(y-.899-.49*x,.002,aa)*step(.097,x)*step(.04,z);
			float fade = band(x-.087,.014,.06)*smoothstep(.03,.115,z)*band(y-.678,.12,.275);
			// Keep the dye hue on black denim as well as indigo.
			float wear = fade*(.65+.36*warp)+.41*band(knee,.012,.065);
			cloth *= 1.+wear*vec3(.56,.43,.32);
			float hip = y-.866-.31*x+.012*side+.012*cloud;
			fold += (.73*crease(hip/.008)+.54*crease((hip+.038-.15*x)/.007))
				*band(x-.078,.022,.066)*smoothstep(.04,.10,z);
		}
		seam += band(z-.021,.002,aa)*smoothstep(.098,.14,x)+band(y-.14,.002,aa);
		if (cut==JOGGER) {
			float elastic = 1.-smoothstep(.151,.155,y);
			shade *= 1.-elastic*(.29+.052*thread(x*152.));
			seam += .54*band(y-.157,.002,aa);
			float piping = band(z-.018,.004,aa)*smoothstep(.128,.15,x);
			cloth = mix(cloth,vec3(.56,.55,.52),piping*.48);
		}
		if (cut==SLACKS) {
			seam *= .33;
			fold *= .37;
			relief += .003*band(x-.086,.004,.012)*smoothstep(.055,.112,z);
			shade *= 1.-.18*band(x-.092,.003,.009);
		}
		if (y>1.048) cloth = vec3(.054,.038,.021);
	} else {
		rough = cut==OXFORD ? .39 : (cut==9 ? .43 : .72);
		spec = .36;
		shade = .77+.35*base.r;
		float sole = 1.-smoothstep(.027,.033,y);
		cloth = mix(cloth,cut==8 ? vec3(.74,.71,.65) : vec3(.028,.021,.016),sole);
		rough = mix(rough,.86,sole);
		seam = band(y-.031,.002,aa)+band(z-.185,.0016,aa)*step(.048,y);
		float across = abs(x-.079);
		float facing = smoothstep(.054,.074,y)*band(z-.132,.048,aa);
		if (cut==8) {
			// Reinforced toe, side panels, heel counter and layered rubber sole.
			float toe = smoothstep(.173,.181,z+.36*across);
			float heel = 1.-smoothstep(.018,.023,z-.22*y);
			float side_panel = smoothstep(.032,.051,across)*step(.032,y);
			cloth *= 1.-.21*max(toe,heel)*(1.-sole);
			float inset = band(y-.061+.18*(z-.105),.014,aa)*band(z-.10,.049,aa);
			cloth = mix(cloth,vec3(.255,.306,.354),side_panel*inset*.84);
			seam += band(z+.36*across-.178,.002,aa)*(1.-sole);
			cloth = mix(cloth,vec3(.21,.214,.213),1.-smoothstep(.005,.011,y));
			seam += .55*band(y-.023,.0015,aa);
		} else if (cut==OXFORD) {
			float toe_edge = z+.16*across-.186;
			seam += band(toe_edge,.0018,aa)*(1.-sole);
			seam += .72*band(toe_edge-.006,.001,aa)*(1.-sole);
			shade *= .83+.13*smoothstep(.185,.237,z);
			cloth = mix(cloth,vec3(.125,.076,.037),band(y-.027,.0018,aa));
		}
		float laces = band(across,.029,aa)*facing;
		float cross_a = abs(fract((z+.32*(x-.079))/.019)-.5);
		float cross_b = abs(fract((z-.32*(x-.079))/.019)-.5);
		float lace = laces*band(min(cross_a,cross_b),.107,aa*44.);
		cloth *= 1.-.34*laces;
		cloth = mix(cloth,cut==8 ? vec3(.91,.89,.84) : (cut==OXFORD ? vec3(.052,.034,.028) : vec3(.24,.149,.087)),lace);
		relief += lace*.0018;
	}
	if (upper || pants) {
		float fibre = (knit || cut==4) ? .16 : (fleece || jeans ? .13 : .068);
		// Mottled yarns and fine, directional ridges catch light differently.
		float mottling = fine+.56*slub+.32*cloud;
		shade *= 1.+fibre*mottling+weave*yarn;
		rough = clamp(rough+.045*mottling+.04*fold,.32,.98);
		float tension = (padded || cut==2) ? .00085 : .00068;
		relief += tension*(warp+.63*weft)+.00016*mottling+.0015*weave*yarn;
		if (cut==4) shade *= .89;
		if (cut==1) shade *= .85;
		if (jeans) shade *= 1.+.13*warp;
		// Let stitches merge into a continuous seam at a distance.
		float stitch = thread((p.x+p.y)*186.);
		shade *= 1.-(.29-.095*stitch)*min(1.8,seam);
		relief -= (.0012-.00036*stitch)*seam;
		shade *= 1.-.21*fold;
		relief -= (knit || fleece ? .0048 : .0041)*fold;
	} else {
		shade *= (1.+fine*.073+slub*.036+cloud*.047+weave*yarn)*(1.-.32*min(1.8,seam));
		relief += -.001*seam+.0018*weave*yarn+.00012*fine;
	}
	vec3 hardware = (cut==5 || cut==POLO) ? vec3(.82) : vec3(.037,.022,.014)+vec3(.18,.115,.065)*button_light*button_light;
	if (piece==12) {
		float shoulder = smoothstep(1.41,1.54,y);
		float stripe = mix(x-.105,(UV.x-.5)*.079,shoulder);
		float braces = band(stripe,.021,aa)*smoothstep(1.23,1.24,y);
		float tape = max(braces,max(band(y-1.235,.022,aa),band(y-1.132,.022,aa)));
		float trim = max(band(y-1.002,.012,aa),band(UV.x-1.,.055,aa*5.)*smoothstep(1.28,1.32,y));
		trim = max(trim,band(UV.x,.046,aa*5.)*step(.026,z));
		cloth = mix(vec3(.98,.235,.016),vec3(.74,.79,.75),tape);
		float pocket = band(x-.086,.058,aa)*step(.065,z)*band(y-1.061,.039,aa);
		cloth *= 1.-pocket*(.12+.46*band(y-1.083,.004,aa));
		cloth = mix(cloth,vec3(.032,.042,.045),trim);
		shade *= 1.+.12*cloud+.07*fine-.14*crease((y-1.065+.14*x)/.013);
		rough = mix(.85,.41,tape);
		spec = mix(.2,.54,tape);
	}
	cloth = mix(cloth*shade,hardware,button);
	relief += .002*button;
	// Screen-space height gradient works on both the imported and generated skin.
	vec3 n = FRONT_FACING ? NORMAL : -NORMAL;
	vec3 du = cross(dFdy(VERTEX),n);
	vec3 dv = cross(n,dFdx(VERTEX));
	float area = dot(dFdx(VERTEX),du);
	vec3 slope = (du*dFdx(relief)+dv*dFdy(relief))*sign(area)/max(abs(area),1e-8);
	NORMAL = normalize(n-slope*min(1.,.46/max(length(slope),.001))*(skin ? 0. : 1.));
	// Soft grazing reflection from raised fibres, excluding skin and hardware.
	if ((upper || pants) && !skin) {
		float grazing = pow(1.-clamp(dot(NORMAL,VIEW),0.,1.),2.5);
		cloth += (sqrt(max(cloth,vec3(0.)))+.09)*fuzz*grazing*(1.-button);
	}
	ALBEDO = skin ? (base.r-base.b>.06 ? base : vec3(.54,.31,.19)) : cloth;
	ROUGHNESS = mix(rough,.36,button);
	SPECULAR = mix(spec,.48,button);
}
