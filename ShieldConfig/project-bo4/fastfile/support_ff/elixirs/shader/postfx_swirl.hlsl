// Black Ops 3's postfx_swirl pixel shader (Eye Candy's generic_filter_candy_*), on the bindings of Black Ops 4's copy of it
// (techset 53d1002c644efc79), which lost the turning, the pulse and the motes' rotation.
// BO4's scene is in Rec.2020 and isn't scaled: the maps are taken to it, BO3's 32768 is gone.

Texture2D frameBuffer : register(t0);
Texture2D revealMap : register(t6);
Texture2D colorMap : register(t7);
Texture2D colorMask : register(t10);
Texture2D motesMap : register(t11);
SamplerState bilinearClamp : register(s1);
SamplerState bilinearWrap : register(s2);

cbuffer Globals : register(b0)
{
	float4 warp;       // z: the pixels of warp
	float4 scroll;     // the candy's scales (x, y) and speed (z)
	float4 motes;      // the motes' scroll (xy), their degrees a second (z), alpha blending (w)
	float4 spin;       // the candy's turn (x, radians a second), its pulse's depth (y) and rate (z)
};

cbuffer Scene : register(b2)
{
	float4 scene[90];  // 61 the target's size (zw one over it), 89 the time (w)
};

cbuffer Generics : register(b4)
{
	float4 scriptVector0;  // x the warp, y the motes, z the candy
};

static const float ASPECT = 0.5625;
static const float TAU = 6.283185;

float4 toScene(float4 c)
{
	return float4(
		dot(c.rgb, float3(0.627404, 0.329283, 0.043313)),
		dot(c.rgb, float3(0.069097, 0.919540, 0.011362)),
		dot(c.rgb, float3(0.016391, 0.088013, 0.895595)),
		c.a);
}

float4 candy(float2 p, float scale)
{
	return toScene(colorMap.Sample(bilinearWrap, p / scale * 0.5 + 0.5));
}

float4 main(float4 pos : SV_POSITION, float2 uv : TEXCOORD0) : SV_TARGET
{
	const float time = scene[89].w;
	const float2 p = uv * 2.0 - 1.0;

	// the candy: two pairs of layers of it, growing and fading into each other
	float sn, cs;
	sincos(spin.x * time, sn, cs);
	const float2 wide = p * float2(1.0, ASPECT);
	const float2 turned = float2(cs * wide.x - sn * wide.y, cs * wide.y + sn * wide.x);
	const float range = scroll.y - scroll.x;
	const float a = frac(scroll.z * time);
	const float b = frac(a + 0.5);
	const float c = frac(b + 0.25);
	const float d = frac(c + 0.5);
	const float4 one = lerp(candy(turned, a * range + scroll.x), candy(turned, b * range + scroll.x), 0.5 - 0.5 * cos(b * TAU));
	const float4 two = lerp(candy(turned, c * range + scroll.x), candy(turned, d * range + scroll.x), 0.5 - 0.5 * cos(d * TAU));
	const float3 sweet = lerp(one.rgb, two.rgb, two.a);
	float alpha = saturate(one.a + two.a);

	// the scene, warped round the edges
	const float edge = (1.0 - revealMap.Sample(bilinearClamp, uv).x) * min(abs(scriptVector0.x), 1.0) * warp.z * scene[61].z;
	const float2 warped = p * (scriptVector0.x > 0.0 ? 1.0 + edge : 1.0 - edge) * 0.5 + 0.5;
	const float4 view = frameBuffer.Sample(bilinearClamp, warped);

	// the motes, turning
	const float2 m = (warped - 0.5) * float2(1.0, ASPECT);
	sincos((motes.z * time + 1.0) * 0.017453, sn, cs);
	const float2 at = float2(cs * m.x + sn * m.y, cs * m.y - sn * m.x) + motes.xy * time * float2(1.0, ASPECT) + 0.5;
	const float4 mote = toScene(motesMap.Sample(bilinearWrap, at));
	const float strength = saturate(scriptVector0.y);
	const float moteAlpha = strength * mote.a;
	const float3 base = lerp(view.rgb, mote.rgb, moteAlpha);

	const float pulse = spin.y * cos(spin.z * time) - spin.y + 1.0;
	alpha *= strength * saturate(colorMask.Sample(bilinearClamp, uv).x * scriptVector0.z) * pulse;

	if (motes.w != 0.0)
	{
		return float4(lerp(base, sweet, alpha), view.a);
	}

	const float3 screened = 1.0 - (1.0 - view.rgb) * (1.0 - mote.rgb * moteAlpha);
	return float4(1.0 - (1.0 - screened) * (1.0 - sweet * alpha), view.a);
}
