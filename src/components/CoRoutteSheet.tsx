import { AnimatePresence, motion } from 'framer-motion';
import { X, Copy, Share2, Users, Heart, Wifi, MapPin } from 'lucide-react';
import { useEffect, useRef, useState } from 'react';
import { toast } from 'sonner';
import { QRCodeSVG } from 'qrcode.react';
import { useRouteStore } from '@/stores/useRouteStore';
import { supabase } from '@/integrations/supabase/client';
import type { RealtimeChannel } from '@supabase/supabase-js';
import { useEscapeKey } from '@/hooks/useEscapeKey';

interface Props {
  open: boolean;
  onClose: () => void;
}

interface Presence {
  user_id: string;
  name: string;
  emoji: string;
  joined_at: string;
}

const EMOJIS = ['🦊', '🐼', '🦁', '🐯', '🐻', '🐨', '🐸', '🐙', '🦄', '🐳'];

const getIdentity = () => {
  let id = localStorage.getItem('routte-uid');
  let name = localStorage.getItem('routte-uname');
  let emoji = localStorage.getItem('routte-uemoji');
  if (!id) { id = crypto.randomUUID(); localStorage.setItem('routte-uid', id); }
  if (!name) { name = 'Traveler ' + Math.floor(Math.random() * 900 + 100); localStorage.setItem('routte-uname', name); }
  if (!emoji) { emoji = EMOJIS[Math.floor(Math.random() * EMOJIS.length)]; localStorage.setItem('routte-uemoji', emoji); }
  return { id, name, emoji };
};

// Deterministic pseudo-position for a given user id (0..1 range on the mini-map).
const positionFor = (uid: string) => {
  let h = 0;
  for (let i = 0; i < uid.length; i++) h = (h * 31 + uid.charCodeAt(i)) >>> 0;
  return {
    x: 0.15 + ((h % 1000) / 1000) * 0.7,
    y: 0.2 + (((h >>> 10) % 1000) / 1000) * 0.6,
  };
};

const CoRoutteSheet = ({ open, onClose }: Props) => {
  useEscapeKey(open, onClose);
  const { coRoutteCode, ensureCoRoutteCode } = useRouteStore();
  const [joinCode, setJoinCode] = useState('');
  const [activeCode, setActiveCode] = useState<string | null>(null);
  const [presence, setPresence] = useState<Presence[]>([]);
  const [pings, setPings] = useState<Array<{ id: string; uid: string }>>([]);
  const channelRef = useRef<RealtimeChannel | null>(null);
  const me = useRef(getIdentity()).current;

  useEffect(() => { if (open) ensureCoRoutteCode(); }, [open, ensureCoRoutteCode]);
  useEffect(() => {
    if (open && coRoutteCode && !activeCode) setActiveCode(coRoutteCode);
  }, [open, coRoutteCode, activeCode]);

  useEffect(() => {
    if (!open || !activeCode) return;
    const channel = supabase.channel(`coroutte:${activeCode}`, {
      config: { presence: { key: me.id } },
    });

    channel
      .on('presence', { event: 'sync' }, () => {
        const state = channel.presenceState<Presence>();
        setPresence(Object.values(state).flat() as any);
      })
      .on('broadcast', { event: 'ping' }, (payload) => {
        const p = payload.payload as { name: string; emoji: string; uid: string };
        toast(`${p.emoji} ${p.name} sent a heart`, { duration: 2000 });
        const id = crypto.randomUUID();
        setPings((arr) => [...arr, { id, uid: p.uid }]);
        setTimeout(() => setPings((arr) => arr.filter((x) => x.id !== id)), 1600);
      })
      .subscribe(async (status) => {
        if (status === 'SUBSCRIBED') {
          await channel.track({
            user_id: me.id, name: me.name, emoji: me.emoji,
            joined_at: new Date().toISOString(),
          } as Presence);
        }
      });

    channelRef.current = channel;
    return () => {
      supabase.removeChannel(channel);
      channelRef.current = null;
      setPresence([]);
    };
  }, [open, activeCode, me.id, me.name, me.emoji]);

  const sendHeart = () => {
    if (!channelRef.current) return;
    channelRef.current.send({
      type: 'broadcast',
      event: 'ping',
      payload: { name: me.name, emoji: me.emoji, uid: me.id },
    });
    const id = crypto.randomUUID();
    setPings((arr) => [...arr, { id, uid: me.id }]);
    setTimeout(() => setPings((arr) => arr.filter((x) => x.id !== id)), 1600);
    toast.success('Heart sent 💖');
  };

  const handleCopy = async () => {
    if (!activeCode) return;
    await navigator.clipboard.writeText(activeCode);
    toast.success('Code copied');
  };

  const handleShare = async () => {
    if (!activeCode) return;
    const text = `Join my ROUTTE: ${activeCode}`;
    if (navigator.share) {
      try { await navigator.share({ title: 'Co-Routte', text }); } catch {}
    } else {
      await navigator.clipboard.writeText(text);
      toast.success('Invite copied');
    }
  };

  const handleJoin = () => {
    const code = joinCode.trim().toUpperCase();
    if (!code) return;
    setActiveCode(code);
    setJoinCode('');
    toast.success(`Joined ${code}`);
  };

  const qrValue = activeCode ? `routte://co/${activeCode}` : 'routte://';

  return (
    <AnimatePresence>
      {open && (
        <motion.div
          initial={{ opacity: 0 }} animate={{ opacity: 1 }} exit={{ opacity: 0 }}
          className="fixed inset-0 z-50 bg-foreground/40 backdrop-blur-sm flex items-end md:items-center justify-center"
          onClick={onClose}
        >
          <motion.div
            initial={{ y: '100%' }} animate={{ y: 0 }} exit={{ y: '100%' }}
            transition={{ type: 'tween', duration: 0.25 }}
            className="w-full max-w-lg md:max-w-xl bg-card rounded-t-3xl md:rounded-3xl md:my-8 p-5 pb-7 space-y-4 max-h-[92vh] md:max-h-[85vh] overflow-y-auto"
            onClick={(e) => e.stopPropagation()}
            role="dialog"
            aria-modal="true"
            aria-label="Co-ROUTTE"
          >
            <div className="flex justify-center"><div className="w-10 h-1 rounded-full bg-border" /></div>

            <div className="flex items-start justify-between">
              <div>
                <div className="inline-flex items-center gap-1.5 px-2 py-0.5 rounded-full bg-coral-light text-accent text-[9px] font-bold uppercase tracking-wider mb-1.5">
                  <Wifi className="w-2.5 h-2.5" /> Live · {presence.length} online
                </div>
                <h2 className="text-lg font-display font-bold text-foreground">Co-Routte</h2>
                <p className="text-xs text-muted-foreground">
                  Room <span className="font-mono-data font-bold text-foreground">{activeCode || '—'}</span>
                </p>
              </div>
              <button onClick={onClose} aria-label="Close Co-Routte" className="text-muted-foreground p-2 -m-2 focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-ring rounded-full"><X className="w-4 h-4" /></button>
            </div>

            {/* Live mini-map with floating dots */}
            <div className="relative h-44 rounded-2xl overflow-hidden border border-border surface-2">
              {/* Faux map grid */}
              <div className="absolute inset-0" style={{
                background:
                  'radial-gradient(circle at 30% 40%, hsl(var(--accent) / 0.08), transparent 40%),' +
                  'radial-gradient(circle at 70% 60%, hsl(var(--accent) / 0.06), transparent 45%)',
              }} />
              <svg className="absolute inset-0 w-full h-full opacity-[0.08]" preserveAspectRatio="none">
                <defs>
                  <pattern id="co-grid" width="22" height="22" patternUnits="userSpaceOnUse">
                    <path d="M22 0 L0 0 0 22" fill="none" stroke="currentColor" strokeWidth="0.5" className="text-foreground" />
                  </pattern>
                </defs>
                <rect width="100%" height="100%" fill="url(#co-grid)" />
              </svg>

              {/* Dots */}
              {presence.map((p) => {
                const pos = positionFor(p.user_id);
                const isMe = p.user_id === me.id;
                const pinging = pings.some((x) => x.uid === p.user_id);
                return (
                  <div
                    key={p.user_id}
                    className="absolute -translate-x-1/2 -translate-y-1/2"
                    style={{ left: `${pos.x * 100}%`, top: `${pos.y * 100}%` }}
                  >
                    {pinging && (
                      <motion.div
                        initial={{ scale: 0.6, opacity: 0.7 }}
                        animate={{ scale: 2.4, opacity: 0 }}
                        transition={{ duration: 1.2, ease: 'easeOut' }}
                        className="absolute inset-0 rounded-full bg-accent/40"
                      />
                    )}
                    <div className={`relative w-9 h-9 rounded-full flex items-center justify-center text-base border-2 shadow-lg ${
                      isMe ? 'bg-gradient-accent border-accent' : 'bg-card border-border'
                    }`}>
                      {p.emoji}
                      <span className="absolute -bottom-0.5 -right-0.5 w-2.5 h-2.5 rounded-full bg-emerald-400 border-2 border-card" />
                    </div>
                    <span className="absolute left-1/2 -translate-x-1/2 mt-1 text-[9px] font-bold text-foreground whitespace-nowrap bg-background/80 backdrop-blur-sm px-1.5 py-0.5 rounded-full">
                      {isMe ? 'You' : p.name.split(' ')[0]}
                    </span>
                  </div>
                );
              })}

              {presence.length === 0 && (
                <div className="absolute inset-0 flex flex-col items-center justify-center text-center gap-1.5 text-muted-foreground">
                  <MapPin className="w-5 h-5 opacity-50" />
                  <p className="text-[11px]">Waiting for travelers…</p>
                </div>
              )}

              {/* My location indicator */}
              <div className="absolute top-2 left-2 inline-flex items-center gap-1 px-2 py-0.5 rounded-full bg-background/80 backdrop-blur-sm text-[9px] font-bold uppercase tracking-wider text-foreground">
                <span className="w-1.5 h-1.5 rounded-full bg-accent animate-pulse" /> Live map
              </div>
            </div>

            {/* QR + Code */}
            <div className="rounded-2xl surface-2 p-4 flex items-center gap-4">
              <div className="w-24 h-24 rounded-xl bg-white p-2 flex items-center justify-center flex-shrink-0">
                <QRCodeSVG value={qrValue} size={80} level="M" />
              </div>
              <div className="flex-1 min-w-0">
                <p className="text-[10px] font-mono-data uppercase tracking-wider text-muted-foreground">Your code</p>
                <p className="text-2xl font-display font-bold text-foreground tracking-wider">{activeCode || '—'}</p>
                <p className="text-[10px] text-muted-foreground mt-0.5">Scan or share to invite.</p>
              </div>
            </div>

            {/* 3 actions (6/3/1) */}
            <div className="grid grid-cols-3 gap-2">
              <button onClick={handleCopy} className="h-11 rounded-xl border hairline surface-2 flex items-center justify-center gap-1.5 text-xs font-medium text-foreground hover:border-accent/40 transition-colors">
                <Copy className="w-3.5 h-3.5" /> Copy
              </button>
              <button onClick={sendHeart} className="h-11 rounded-xl border hairline surface-2 flex items-center justify-center gap-1.5 text-xs font-medium text-accent hover:border-accent/40 transition-colors">
                <Heart className="w-3.5 h-3.5" /> Heart
              </button>
              <button onClick={handleShare} className="h-11 rounded-xl bg-gradient-accent text-accent-foreground flex items-center justify-center gap-1.5 text-xs font-bold glow-accent">
                <Share2 className="w-3.5 h-3.5" /> Share
              </button>
            </div>

            {/* Join another room */}
            <div className="pt-2 border-t border-border/50">
              <p className="text-[10px] font-mono-data uppercase tracking-wider text-muted-foreground mb-2">Join another room</p>
              <div className="flex gap-2">
                <input
                  value={joinCode}
                  onChange={(e) => setJoinCode(e.target.value)}
                  placeholder="RTT-XXXX"
                  className="flex-1 h-11 px-3 rounded-xl bg-background border border-border text-sm font-display font-bold tracking-wider uppercase focus:outline-none focus:ring-2 focus:ring-ring/30"
                />
                <button onClick={handleJoin} className="h-11 px-5 rounded-xl bg-foreground text-background text-sm font-bold">
                  <Users className="w-4 h-4 inline mr-1" /> Join
                </button>
              </div>
              {activeCode && activeCode !== coRoutteCode && (
                <button onClick={() => setActiveCode(coRoutteCode)} className="mt-2 text-[10px] text-muted-foreground hover:text-foreground">
                  ← Back to your room
                </button>
              )}
            </div>
          </motion.div>
        </motion.div>
      )}
    </AnimatePresence>
  );
};

export default CoRoutteSheet;
