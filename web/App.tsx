import { useState, useEffect, useCallback } from 'react';
import { isDebug, useNuiEvent, fetchNui } from './hooks/useNui';

// Types
interface SpawnLocation {
  name: string;
  label: string;
  description: string;
}

interface LocaleStrings {
  spawn: string;
  lastPosition: string;
}

interface SpawnData {
  spawns: SpawnLocation[];
  lastPosition: { x: number; y: number; z: number; w: number } | null;
  locale: LocaleStrings;
}

// Mock data for development
const mockSpawnData: SpawnData = {
  spawns: [
    { name: 'mirror_park', label: 'MIRROR PARK', description: 'Mirror Park Blvd' },
    { name: 'legion_square', label: 'LEGION SQUARE', description: 'Legion Square Plaza' },
    { name: 'vinewood', label: 'VINEWOOD', description: 'Vinewood Boulevard' },
    { name: 'del_pierro', label: 'DEL PIERRO', description: 'Del Pierro Beach' },
    { name: 'airport', label: 'LS AIRPORT', description: 'Los Santos International' },
    { name: 'paleto_bay', label: 'PALETO BAY', description: 'Paleto Bay Town Center' },
  ],
  lastPosition: { x: 235.0, y: -870.0, z: 30.0, w: 0.0 },
  locale: {
    spawn: 'SPAWN',
    lastPosition: 'Select Last Position',
  },
};

// Color theme
const colors = {
  accent: '#3effb8', // Mint green
  accentHover: '#2ceaa5',
  text: '#ffffff',
  textMuted: 'rgba(255, 255, 255, 0.75)',
  bgDark: 'rgba(0, 0, 0, 0.55)',
  bgLighter: 'rgba(0, 0, 0, 0.35)',
  border: 'rgba(255, 255, 255, 0.15)',
};

export default function App() {
  const [visible, setVisible] = useState(isDebug);
  const [spawnData, setSpawnData] = useState<SpawnData | null>(null);
  const [currentIndex, setCurrentIndex] = useState(0);
  const [isLoading, setIsLoading] = useState(false);
  const [isTransitioning, setIsTransitioning] = useState(false);

  const spawns = spawnData?.spawns || [];
  const currentSpawn = spawns[currentIndex];
  const locale = spawnData?.locale || mockSpawnData.locale;
  const showLastPosition = spawnData?.lastPosition !== null;

  // NUI Events
  useNuiEvent('setVisible', (data: { visible: boolean }) => setVisible(data.visible));
  useNuiEvent('setSpawnData', (data: SpawnData) => {
    setSpawnData(data);
    setCurrentIndex(0);
  });

  // Navigation
  const navigate = useCallback((direction: 'prev' | 'next') => {
    if (isTransitioning || spawns.length <= 1) return;
    
    setIsTransitioning(true);
    setCurrentIndex((prev) => {
      if (direction === 'next') {
        return prev >= spawns.length - 1 ? 0 : prev + 1;
      }
      return prev <= 0 ? spawns.length - 1 : prev - 1;
    });
    
    setTimeout(() => setIsTransitioning(false), 300);
  }, [spawns.length, isTransitioning]);

  // Spawn selection
  const selectSpawn = useCallback(async (spawnName: string) => {
    if (isLoading) return;
    setIsLoading(true);
    await fetchNui('selectSpawn', { spawnName }, { success: true });
    setVisible(false);
  }, [isLoading]);

  // Last position selection
  const selectLastPosition = useCallback(async () => {
    if (isLoading) return;
    setIsLoading(true);
    await fetchNui('selectLastPosition', {}, { success: true });
    setVisible(false);
  }, [isLoading]);

  // Preview spawn (camera transition)
  const previewSpawn = useCallback((spawnName: string) => {
    fetchNui('previewSpawn', { spawnName }, { success: true });
  }, []);

  // Update camera on spawn change
  useEffect(() => {
    if (currentSpawn && visible) {
      previewSpawn(currentSpawn.name);
    }
  }, [currentIndex, currentSpawn, visible, previewSpawn]);

  // Keyboard navigation
  useEffect(() => {
    if (!visible) return;

    const handleKeyDown = (e: KeyboardEvent) => {
      switch (e.key) {
        case 'ArrowLeft':
        case 'a':
        case 'A':
          navigate('prev');
          break;
        case 'ArrowRight':
        case 'd':
        case 'D':
          navigate('next');
          break;
        case 'Enter':
        case ' ':
          if (currentSpawn) selectSpawn(currentSpawn.name);
          break;
      }
    };

    window.addEventListener('keydown', handleKeyDown);
    return () => window.removeEventListener('keydown', handleKeyDown);
  }, [visible, navigate, selectSpawn, currentSpawn]);

  if (!visible) return null;

  return (
    <div style={{
      position: 'fixed',
      inset: 0,
      display: 'flex',
      alignItems: 'flex-end',
      justifyContent: 'center',
      paddingBottom: '15vh',
      fontFamily: '"Inter", "Segoe UI", system-ui, sans-serif',
      pointerEvents: 'none',
    }}>
      <div style={{
        display: 'flex',
        flexDirection: 'column',
        alignItems: 'center',
        gap: '20px',
        pointerEvents: 'auto',
      }}>
        {/* Location Info */}
        <div style={{
          display: 'flex',
          flexDirection: 'column',
          alignItems: 'center',
          gap: '4px',
          opacity: isTransitioning ? 0 : 1,
          transform: isTransitioning ? 'translateY(10px)' : 'translateY(0)',
          transition: 'all 0.3s cubic-bezier(0.4, 0, 0.2, 1)',
        }}>
          <div style={{
            fontSize: '42px',
            fontWeight: 700,
            letterSpacing: '3px',
            color: colors.text,
            textTransform: 'uppercase',
            textShadow: '0 2px 20px rgba(0, 0, 0, 0.8)',
          }}>
            {currentSpawn?.label || 'LOADING'}
          </div>
          <div style={{
            fontSize: '15px',
            fontWeight: 500,
            letterSpacing: '1px',
            color: colors.textMuted,
          }}>
            {currentSpawn?.description || ''}
          </div>
        </div>

        {/* Main Controls Row */}
        <div style={{
          display: 'flex',
          alignItems: 'center',
          gap: '16px',
        }}>
          {/* Left Arrow */}
          <button
            onClick={() => navigate('prev')}
            disabled={spawns.length <= 1}
            style={{
              width: '52px',
              height: '52px',
              background: colors.bgDark,
              border: 'none',
              borderRadius: '12px',
              color: colors.text,
              cursor: 'pointer',
              display: 'flex',
              alignItems: 'center',
              justifyContent: 'center',
              transition: 'all 0.2s ease',
            }}
            onMouseEnter={(e) => {
              e.currentTarget.style.background = 'rgba(0, 0, 0, 0.75)';
              e.currentTarget.style.transform = 'scale(1.05)';
            }}
            onMouseLeave={(e) => {
              e.currentTarget.style.background = colors.bgDark;
              e.currentTarget.style.transform = 'scale(1)';
            }}
          >
            <svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2.5" strokeLinecap="round" strokeLinejoin="round">
              <polyline points="15 18 9 12 15 6" />
            </svg>
          </button>

          {/* Spawn Button */}
          <button
            onClick={() => currentSpawn && selectSpawn(currentSpawn.name)}
            disabled={isLoading || !currentSpawn}
            style={{
              padding: '18px 56px',
              background: colors.accent,
              border: 'none',
              borderRadius: '14px',
              color: '#0a1612',
              fontSize: '17px',
              fontWeight: 700,
              letterSpacing: '2px',
              cursor: 'pointer',
              transition: 'all 0.2s ease',
              boxShadow: '0 4px 30px rgba(62, 255, 184, 0.35)',
            }}
            onMouseEnter={(e) => {
              e.currentTarget.style.background = colors.accentHover;
              e.currentTarget.style.transform = 'translateY(-2px)';
              e.currentTarget.style.boxShadow = '0 6px 40px rgba(62, 255, 184, 0.5)';
            }}
            onMouseLeave={(e) => {
              e.currentTarget.style.background = colors.accent;
              e.currentTarget.style.transform = 'translateY(0)';
              e.currentTarget.style.boxShadow = '0 4px 30px rgba(62, 255, 184, 0.35)';
            }}
          >
            {isLoading ? 'LOADING...' : locale.spawn}
          </button>

          {/* Right Arrow */}
          <button
            onClick={() => navigate('next')}
            disabled={spawns.length <= 1}
            style={{
              width: '52px',
              height: '52px',
              background: colors.bgDark,
              border: 'none',
              borderRadius: '12px',
              color: colors.text,
              cursor: 'pointer',
              display: 'flex',
              alignItems: 'center',
              justifyContent: 'center',
              transition: 'all 0.2s ease',
            }}
            onMouseEnter={(e) => {
              e.currentTarget.style.background = 'rgba(0, 0, 0, 0.75)';
              e.currentTarget.style.transform = 'scale(1.05)';
            }}
            onMouseLeave={(e) => {
              e.currentTarget.style.background = colors.bgDark;
              e.currentTarget.style.transform = 'scale(1)';
            }}
          >
            <svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2.5" strokeLinecap="round" strokeLinejoin="round">
              <polyline points="9 18 15 12 9 6" />
            </svg>
          </button>
        </div>

        {/* Last Position Button */}
        {showLastPosition && (
          <button
            onClick={selectLastPosition}
            disabled={isLoading}
            style={{
              padding: '12px 28px',
              background: colors.bgLighter,
              border: `1px solid ${colors.border}`,
              borderRadius: '50px',
              color: colors.textMuted,
              fontSize: '13px',
              fontWeight: 500,
              letterSpacing: '0.5px',
              cursor: 'pointer',
              transition: 'all 0.2s ease',
            }}
            onMouseEnter={(e) => {
              e.currentTarget.style.borderColor = 'rgba(255, 255, 255, 0.35)';
              e.currentTarget.style.color = colors.text;
              e.currentTarget.style.background = 'rgba(0, 0, 0, 0.5)';
            }}
            onMouseLeave={(e) => {
              e.currentTarget.style.borderColor = colors.border;
              e.currentTarget.style.color = colors.textMuted;
              e.currentTarget.style.background = colors.bgLighter;
            }}
          >
            {locale.lastPosition}
          </button>
        )}

        {/* Indicators */}
        {spawns.length > 1 && (
          <div style={{
            display: 'flex',
            gap: '8px',
            marginTop: '8px',
          }}>
            {spawns.map((spawn, index) => (
              <button
                key={spawn.name}
                onClick={() => {
                  if (index !== currentIndex && !isTransitioning) {
                    setIsTransitioning(true);
                    setCurrentIndex(index);
                    setTimeout(() => setIsTransitioning(false), 300);
                  }
                }}
                style={{
                  width: index === currentIndex ? '20px' : '8px',
                  height: '8px',
                  background: index === currentIndex ? colors.accent : 'rgba(255, 255, 255, 0.25)',
                  border: 'none',
                  borderRadius: '4px',
                  cursor: 'pointer',
                  transition: 'all 0.25s ease',
                }}
              />
            ))}
          </div>
        )}
      </div>
    </div>
  );
}
