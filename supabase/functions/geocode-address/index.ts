// Forward geocoding via Google Maps gateway — text → lat/lng
import { corsHeaders } from 'npm:@supabase/supabase-js@2/cors';

const GMAPS_GATEWAY = 'https://connector-gateway.lovable.dev/google_maps';

Deno.serve(async (req) => {
  if (req.method === 'OPTIONS') return new Response('ok', { headers: corsHeaders });
  try {
    const { query } = await req.json();
    if (!query || typeof query !== 'string') {
      return new Response(JSON.stringify({ error: 'query required' }), {
        status: 400, headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      });
    }
    const LOVABLE_API_KEY = Deno.env.get('LOVABLE_API_KEY')!;
    const GOOGLE_MAPS_API_KEY = Deno.env.get('GOOGLE_MAPS_API_KEY')!;
    const res = await fetch(
      `${GMAPS_GATEWAY}/maps/api/geocode/json?address=${encodeURIComponent(query)}&language=th`,
      {
        headers: {
          'Authorization': `Bearer ${LOVABLE_API_KEY}`,
          'X-Connection-Api-Key': GOOGLE_MAPS_API_KEY,
        },
      },
    );
    const data = await res.json();
    const loc = data?.results?.[0]?.geometry?.location;
    if (!loc) {
      return new Response(JSON.stringify({ error: 'not found', query }), {
        status: 404, headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      });
    }
    return new Response(
      JSON.stringify({
        lat: loc.lat,
        lng: loc.lng,
        formatted: data.results[0].formatted_address,
        placeId: data.results[0].place_id,
      }),
      { headers: { ...corsHeaders, 'Content-Type': 'application/json' } },
    );
  } catch (e) {
    return new Response(JSON.stringify({ error: e instanceof Error ? e.message : 'unknown' }), {
      status: 500, headers: { ...corsHeaders, 'Content-Type': 'application/json' },
    });
  }
});
