'use client';

import React, { useState, useEffect } from 'react';
import AdminShell from '@/components/AdminShell';
import MetricCard from '@/components/MetricCard';
import { AvatarAssetDTO } from '@/services/avatarService';
import {
  Palette,
  Search,
  Plus,
  Sparkles,
  Shirt,
  Glasses,
  Trash2,
  X,
  Crown,
  CheckCircle2,
  Shuffle,
  Download,
  UserCheck,
  Edit,
  Smile,
  Eye,
  Lock,
} from 'lucide-react';

export default function AvatarStudioPage() {
  const [assets, setAssets] = useState<AvatarAssetDTO[]>([]);
  const [loading, setLoading] = useState(true);
  const [search, setSearch] = useState('');
  const [categoryFilter, setCategoryFilter] = useState('All');

  // Live Vector Avatar Customizer State
  const [gender, setGender] = useState<'male' | 'female'>('male');
  const [skinTone, setSkinTone] = useState('#F0C49F');
  const [hairStyle, setHairStyle] = useState('male_slick_flick');
  const [hairColor, setHairColor] = useState('#2C1D11');
  const [facialHair, setFacialHair] = useState('short_beard');
  const [glasses, setGlasses] = useState('glasses_round_retro');
  const [outfit, setOutfit] = useState('outfit_varsity_matcha');
  const [expression, setExpression] = useState<'smile' | 'focused' | 'wink'>('smile');
  const [bgDiscColor, setBgDiscColor] = useState('#E8F2D8');
  const [appliedFeedback, setAppliedFeedback] = useState<string | null>(null);

  // Modals & Form State
  const [isAddModalOpen, setIsAddModalOpen] = useState(false);
  const [isEditModalOpen, setIsEditModalOpen] = useState(false);
  const [selectedAsset, setSelectedAsset] = useState<AvatarAssetDTO | null>(null);

  const [formData, setFormData] = useState<{
    title: string;
    category: AvatarAssetDTO['category'];
    assetKey: string;
    sparksCost: number;
    forGender: AvatarAssetDTO['forGender'];
    rarity: AvatarAssetDTO['rarity'];
    isDefaultUnlocked: boolean;
    isPaywallExclusive: boolean;
  }>({
    title: '',
    category: 'outfit',
    assetKey: '',
    sparksCost: 150,
    forGender: 'all',
    rarity: 'epic',
    isDefaultUnlocked: false,
    isPaywallExclusive: false,
  });

  const fetchAssets = async () => {
    setLoading(true);
    try {
      const res = await fetch('/api/admin/avatar');
      const json = await res.json();
      if (json.success) {
        setAssets(json.data);
      }
    } catch (err) {
      console.error('Failed to load avatar assets', err);
    } finally {
      setLoading(false);
    }
  };

  useEffect(() => {
    fetchAssets();
  }, []);

  // Archetype Presets
  const applyArchetype = (type: string) => {
    if (type === 'code_architect') {
      setGender('male');
      setSkinTone('#F0C49F');
      setHairStyle('male_slick_flick');
      setHairColor('#2C1D11');
      setFacialHair('short_beard');
      setGlasses('glasses_round_retro');
      setOutfit('outfit_varsity_matcha');
      setExpression('smile');
      setBgDiscColor('#E8F2D8');
    } else if (type === 'botanical_scholar') {
      setGender('female');
      setSkinTone('#FDE2D0');
      setHairStyle('female_long_wave');
      setHairColor('#5B8A3C');
      setFacialHair('none');
      setGlasses('glasses_round_retro');
      setOutfit('outfit_oxford_blazer');
      setExpression('smile');
      setBgDiscColor('#D6EAC0');
    } else if (type === 'cyber_engineer') {
      setGender('male');
      setSkinTone('#D39D73');
      setHairStyle('male_buzz_fade');
      setHairColor('#5856D6');
      setFacialHair('classic_mustache');
      setGlasses('glasses_thick_square');
      setOutfit('outfit_tech_lab_coat');
      setExpression('focused');
      setBgDiscColor('#E2E8F0');
    } else if (type === 'creative_nomad') {
      setGender('female');
      setSkinTone('#9D6740');
      setHairStyle('female_high_ponytail');
      setHairColor('#7B3F00');
      setFacialHair('none');
      setGlasses('none');
      setOutfit('outfit_hoodie_purple');
      setExpression('wink');
      setBgDiscColor('#F5D0FE');
    }
  };

  // Surprise Me Randomizer
  const randomizeAvatar = () => {
    const skins = ['#FDE2D0', '#F0C49F', '#D39D73', '#9D6740', '#633D22'];
    const colors = ['#2C1D11', '#4A3728', '#8B5A2B', '#E5A65D', '#5B8A3C', '#5856D6'];
    const maleHairs = ['male_slick_flick', 'male_side_part', 'male_afro_curly', 'male_buzz_fade'];
    const femaleHairs = ['female_long_wave', 'female_high_ponytail', 'female_ribbon_bob', 'female_pixie_cut'];
    const beards = ['short_beard', 'classic_mustache', 'full_scholar_beard', 'none'];
    const specs = ['glasses_round_retro', 'glasses_thick_square', 'glasses_aviator_dark', 'none'];
    const outfits = ['outfit_varsity_matcha', 'outfit_oxford_blazer', 'outfit_hoodie_purple', 'outfit_polo_cyan', 'outfit_tech_lab_coat'];
    const expressions: ('smile' | 'focused' | 'wink')[] = ['smile', 'focused', 'wink'];
    const bgs = ['#E8F2D8', '#D6EAC0', '#E2E8F0', '#F5D0FE', '#FEF08A'];

    const chosenGender = Math.random() > 0.5 ? 'male' : 'female';
    setGender(chosenGender);
    setSkinTone(skins[Math.floor(Math.random() * skins.length)]);
    setHairColor(colors[Math.floor(Math.random() * colors.length)]);
    setHairStyle(
      chosenGender === 'male'
        ? maleHairs[Math.floor(Math.random() * maleHairs.length)]
        : femaleHairs[Math.floor(Math.random() * femaleHairs.length)]
    );
    setFacialHair(chosenGender === 'male' ? beards[Math.floor(Math.random() * beards.length)] : 'none');
    setGlasses(specs[Math.floor(Math.random() * specs.length)]);
    setOutfit(outfits[Math.floor(Math.random() * outfits.length)]);
    setExpression(expressions[Math.floor(Math.random() * expressions.length)]);
    setBgDiscColor(bgs[Math.floor(Math.random() * bgs.length)]);
  };

  // Apply to Student Profile
  const applyToStudent = async () => {
    try {
      const res = await fetch('/api/admin/students', {
        method: 'PUT',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({
          id: 'std_001',
          avatarStyle: hairStyle,
        }),
      });
      const json = await res.json();
      if (json.success) {
        setAppliedFeedback('Avatar fitted & synced to Zain Ul Abedin (PTUT)!');
        setTimeout(() => setAppliedFeedback(null), 3500);
      }
    } catch (err) {
      console.error('Failed to apply avatar to student', err);
    }
  };

  const handleSaveAsset = async (e: React.FormEvent) => {
    e.preventDefault();
    try {
      if (isEditModalOpen && selectedAsset) {
        const res = await fetch('/api/admin/avatar', {
          method: 'PUT',
          headers: { 'Content-Type': 'application/json' },
          body: JSON.stringify({ id: selectedAsset.id, ...formData }),
        });
        const json = await res.json();
        if (json.success) {
          setAssets((prev) =>
            prev.map((a) => (a.id === selectedAsset.id ? json.data : a))
          );
          setIsEditModalOpen(false);
        }
      } else {
        const res = await fetch('/api/admin/avatar', {
          method: 'POST',
          headers: { 'Content-Type': 'application/json' },
          body: JSON.stringify(formData),
        });
        const json = await res.json();
        if (json.success) {
          setAssets((prev) => [json.data, ...prev]);
          setIsAddModalOpen(false);
        }
      }
    } catch (err) {
      console.error('Error saving avatar asset', err);
    }
  };

  const handleDeleteAsset = async (id: string) => {
    if (!confirm('Remove this asset from avatar studio catalog?')) return;
    try {
      const res = await fetch(`/api/admin/avatar?id=${id}`, { method: 'DELETE' });
      const json = await res.json();
      if (json.success) {
        setAssets((prev) => prev.filter((a) => a.id !== id));
      }
    } catch (err) {
      console.error('Error deleting asset', err);
    }
  };

  const filteredAssets = assets.filter((asset) => {
    const matchesSearch = asset.title.toLowerCase().includes(search.toLowerCase());
    const matchesCat = categoryFilter === 'All' || asset.category === categoryFilter;
    return matchesSearch && matchesCat;
  });

  return (
    <AdminShell
      title="Avatar Customization Studio & Asset Engine"
      subtitle="Layered Vector Character Engine, Live Student Fitting Room & Catalog Governance"
      onRefresh={fetchAssets}
      isRefreshing={loading}
    >
      <div className="space-y-8">
        {/* KPI Strip */}
        <div className="grid grid-cols-1 gap-5 sm:grid-cols-4">
          <MetricCard
            title="Total Assets"
            value={assets.length.toString()}
            subtitle="Layered Catalog"
            isImportant={true}
            icon={Palette}
            iconColor="#5B8A3C"
          />
          <MetricCard
            title="Pro Exclusive Drops"
            value={assets.filter((a) => a.isPaywallExclusive).length.toString()}
            subtitle="VIP Perks"
            icon={Crown}
            iconColor="#FF9500"
          />
          <MetricCard
            title="Active Character Engine"
            value="Vector 60 FPS"
            subtitle="Duolingo / Apple Style"
            icon={Sparkles}
            iconColor="#5856D6"
          />
          <MetricCard
            title="Fitted Scholar"
            value="Zain Ul Abedin"
            subtitle="PTUT (24-ST-038)"
            icon={UserCheck}
            iconColor="#34C759"
          />
        </div>

        {/* Live Vector Character Preview & Fitting Room (Thick Border) */}
        <div className="grid grid-cols-1 lg:grid-cols-12 gap-6">
          {/* Left Canvas Preview (5 cols) */}
          <div className="rounded-3xl border-2 border-[#5B8A3C] dark:border-[#8EB665] bg-white dark:bg-[#1B231D] p-6 shadow-sm lg:col-span-5 flex flex-col items-center justify-between">
            <div className="w-full flex items-center justify-between border-b border-[#E2E8DF] dark:border-[#2E3B32] pb-3">
              <div>
                <h3 className="text-sm font-bold text-[#151C16] dark:text-[#F0F4E8]">
                  Live Vector Avatar Canvas
                </h3>
                <p className="text-[11px] text-[#5F7362] dark:text-[#9BAE9A]">
                  Real-time SVG layer rendering engine
                </p>
              </div>

              <span className="rounded-full bg-[#E8F2D8] dark:bg-[#222B25] px-2.5 py-0.5 text-[10.5px] font-bold text-[#5B8A3C] dark:text-[#8EB665] border border-[#5B8A3C]/30">
                Duolingo Vector
              </span>
            </div>

            {/* Scalable Vector Avatar Visual */}
            <div className="my-6 relative flex h-60 w-60 items-center justify-center rounded-3xl bg-[#F6F8F5] dark:bg-[#222B25] border-2 border-[#5B8A3C] shadow-inner overflow-hidden select-none">
              <svg viewBox="0 0 160 160" className="w-52 h-52">
                {/* Background Disc */}
                <circle cx="80" cy="80" r="75" fill={bgDiscColor} />

                {/* Clothing & Outfit Layers */}
                {outfit === 'outfit_varsity_matcha' ? (
                  <g>
                    <path d="M 35 150 C 35 110, 125 110, 125 150 Z" fill="#5B8A3C" stroke="#151C16" strokeWidth="3.5" />
                    <path d="M 65 118 L 80 142 L 95 118" fill="#FAFAFC" stroke="#151C16" strokeWidth="2.5" />
                    <circle cx="80" cy="146" r="3" fill="#FF9500" />
                  </g>
                ) : outfit === 'outfit_oxford_blazer' ? (
                  <g>
                    <path d="M 35 150 C 35 110, 125 110, 125 150 Z" fill="#1B231D" stroke="#151C16" strokeWidth="3.5" />
                    <path d="M 62 116 L 80 148 L 98 116" fill="#5856D6" stroke="#151C16" strokeWidth="2.5" />
                    <path d="M 75 125 L 80 140 L 85 125 Z" fill="#FF9500" />
                  </g>
                ) : outfit === 'outfit_tech_lab_coat' ? (
                  <g>
                    <path d="M 35 150 C 35 110, 125 110, 125 150 Z" fill="#FFFFFF" stroke="#151C16" strokeWidth="3.5" />
                    <path d="M 65 118 L 80 144 L 95 118" fill="#32ADE6" stroke="#151C16" strokeWidth="2.5" />
                    <rect x="92" y="130" width="16" height="14" rx="2" fill="#E2E8DF" stroke="#151C16" strokeWidth="1.5" />
                  </g>
                ) : outfit === 'outfit_hoodie_purple' ? (
                  <g>
                    <path d="M 35 150 C 35 110, 125 110, 125 150 Z" fill="#5856D6" stroke="#151C16" strokeWidth="3.5" />
                    <path d="M 68 120 C 68 135, 92 135, 92 120" stroke="#151C16" strokeWidth="2.5" fill="none" />
                  </g>
                ) : (
                  <g>
                    <path d="M 35 150 C 35 110, 125 110, 125 150 Z" fill="#32ADE6" stroke="#151C16" strokeWidth="3.5" />
                    <path d="M 68 118 L 80 134 L 92 118" fill="#FFFFFF" stroke="#151C16" strokeWidth="2" />
                  </g>
                )}

                {/* Head / Skin Complexion */}
                <circle cx="80" cy="74" r="38" fill={skinTone} stroke="#151C16" strokeWidth="3.5" />

                {/* Rosy Cheeks */}
                <circle cx="56" cy="84" r="5.5" fill="#FF8585" opacity="0.45" />
                <circle cx="104" cy="84" r="5.5" fill="#FF8585" opacity="0.45" />

                {/* Eyes & Expressions */}
                {expression === 'wink' ? (
                  <g>
                    <ellipse cx="65" cy="73" rx="4" ry="6" fill="#151C16" />
                    <circle cx="66" cy="71" r="1.5" fill="#FFFFFF" />
                    <path d="M 90 73 Q 96 68 102 73" stroke="#151C16" strokeWidth="3.5" strokeLinecap="round" fill="none" />
                  </g>
                ) : expression === 'focused' ? (
                  <g>
                    <ellipse cx="65" cy="73" rx="4" ry="5" fill="#151C16" />
                    <ellipse cx="95" cy="73" rx="4" ry="5" fill="#151C16" />
                    <circle cx="66" cy="71.5" r="1.2" fill="#FFFFFF" />
                    <circle cx="96" cy="71.5" r="1.2" fill="#FFFFFF" />
                  </g>
                ) : (
                  <g>
                    <ellipse cx="65" cy="73" rx="4" ry="6" fill="#151C16" />
                    <ellipse cx="95" cy="73" rx="4" ry="6" fill="#151C16" />
                    <circle cx="66" cy="71" r="1.5" fill="#FFFFFF" />
                    <circle cx="96" cy="71" r="1.5" fill="#FFFFFF" />
                  </g>
                )}

                {/* Eyebrows */}
                <path d="M 58 63 Q 66 59 73 63" stroke="#151C16" strokeWidth="2.5" strokeLinecap="round" fill="none" />
                <path d="M 87 63 Q 94 59 102 63" stroke="#151C16" strokeWidth="2.5" strokeLinecap="round" fill="none" />

                {/* Smile / Mouth */}
                {expression === 'focused' ? (
                  <line x1="74" y1="89" x2="86" y2="89" stroke="#151C16" strokeWidth="2.5" strokeLinecap="round" />
                ) : (
                  <path d="M 72 87 Q 80 96 88 87" stroke="#151C16" strokeWidth="2.5" strokeLinecap="round" fill="none" />
                )}

                {/* Glasses / Eyewear Layer */}
                {glasses === 'glasses_round_retro' ? (
                  <g stroke="#151C16" strokeWidth="3" fill="none">
                    <circle cx="65" cy="73" r="12" />
                    <circle cx="95" cy="73" r="12" />
                    <line x1="77" y1="73" x2="83" y2="73" />
                  </g>
                ) : glasses === 'glasses_thick_square' ? (
                  <g stroke="#151C16" strokeWidth="3.5" fill="none">
                    <rect x="52" y="62" width="24" height="22" rx="4" />
                    <rect x="84" y="62" width="24" height="22" rx="4" />
                    <line x1="76" y1="72" x2="84" y2="72" />
                  </g>
                ) : glasses === 'glasses_aviator_dark' ? (
                  <g stroke="#151C16" strokeWidth="3">
                    <path d="M 52 64 Q 65 60 76 64 L 74 80 Q 64 86 54 80 Z" fill="#222B25" />
                    <path d="M 84 64 Q 95 60 108 64 L 106 80 Q 96 86 86 80 Z" fill="#222B25" />
                    <line x1="76" y1="68" x2="84" y2="68" />
                  </g>
                ) : null}

                {/* Facial Hair (Male Only) */}
                {gender === 'male' && facialHair === 'short_beard' ? (
                  <path
                    d="M 58 87 Q 80 114 102 87 Q 80 103 58 87 Z"
                    fill={hairColor}
                    stroke="#151C16"
                    strokeWidth="2"
                  />
                ) : gender === 'male' && facialHair === 'classic_mustache' ? (
                  <path
                    d="M 68 85 Q 80 81 92 85 Q 80 90 68 85 Z"
                    fill={hairColor}
                    stroke="#151C16"
                    strokeWidth="2"
                  />
                ) : gender === 'male' && facialHair === 'full_scholar_beard' ? (
                  <path
                    d="M 52 80 Q 80 125 108 80 Q 80 110 52 80 Z"
                    fill={hairColor}
                    stroke="#151C16"
                    strokeWidth="2.5"
                  />
                ) : null}

                {/* Hair Layer */}
                {gender === 'female' && hairStyle === 'female_long_wave' ? (
                  <g>
                    {/* Back waves */}
                    <path d="M 42 65 C 32 90, 30 135, 45 145 C 52 145, 52 110, 48 85 Z" fill={hairColor} stroke="#151C16" strokeWidth="2.5" />
                    <path d="M 118 65 C 128 90, 130 135, 115 145 C 108 145, 108 110, 112 85 Z" fill={hairColor} stroke="#151C16" strokeWidth="2.5" />
                    {/* Front crown */}
                    <path d="M 42 65 C 42 30, 118 30, 118 65 C 118 48, 102 40, 80 40 C 58 40, 42 48, 42 65 Z" fill={hairColor} stroke="#151C16" strokeWidth="3" />
                  </g>
                ) : gender === 'female' && hairStyle === 'female_high_ponytail' ? (
                  <g>
                    <circle cx="118" cy="42" r="14" fill={hairColor} stroke="#151C16" strokeWidth="2.5" />
                    <path d="M 118 42 C 135 60, 130 110, 120 125 C 115 125, 122 80, 118 52 Z" fill={hairColor} stroke="#151C16" strokeWidth="2.5" />
                    <path d="M 44 65 C 44 32, 116 32, 116 65 C 116 48, 100 42, 80 42 C 60 42, 44 48, 44 65 Z" fill={hairColor} stroke="#151C16" strokeWidth="3" />
                  </g>
                ) : hairStyle === 'male_buzz_fade' ? (
                  <path d="M 46 62 C 46 38, 114 38, 114 62 C 114 48, 102 44, 80 44 C 58 44, 46 48, 46 62 Z" fill={hairColor} stroke="#151C16" strokeWidth="2.5" />
                ) : hairStyle === 'male_afro_curly' ? (
                  <path d="M 38 65 C 30 35, 130 35, 122 65 C 126 40, 95 30, 80 30 C 65 30, 34 40, 38 65 Z" fill={hairColor} stroke="#151C16" strokeWidth="3.5" />
                ) : (
                  <path d="M 44 65 C 44 32, 116 32, 116 65 C 116 50, 100 42, 80 42 C 60 42, 44 50, 44 65 Z" fill={hairColor} stroke="#151C16" strokeWidth="3.5" />
                )}
              </svg>
            </div>

            {/* Action Feedback Banner */}
            {appliedFeedback && (
              <div className="mb-3 w-full rounded-xl bg-[#E8F2D8] dark:bg-[#222B25] p-2 text-center text-xs font-bold text-[#5B8A3C] dark:text-[#8EB665] border border-[#5B8A3C]/40">
                {appliedFeedback}
              </div>
            )}

            {/* Primary Action Buttons */}
            <div className="w-full space-y-2">
              <button
                onClick={applyToStudent}
                className="flex w-full items-center justify-center gap-2 rounded-xl bg-[#5B8A3C] py-2.5 text-xs font-bold text-white hover:bg-[#4d7532] transition-colors shadow-sm"
              >
                <UserCheck className="h-4 w-4" />
                <span>Fit & Sync to Zain Ul Abedin Profile</span>
              </button>

              <button
                onClick={randomizeAvatar}
                className="flex w-full items-center justify-center gap-2 rounded-xl border border-[#E2E8DF] dark:border-[#2E3B32] bg-[#F6F8F5] dark:bg-[#222B25] py-2 text-xs font-semibold text-[#151C16] dark:text-[#F0F4E8] hover:border-[#5B8A3C] transition-colors shadow-sm"
              >
                <Shuffle className="h-3.5 w-3.5 text-[#5B8A3C]" />
                <span>Surprise Me (Curated Randomizer)</span>
              </button>
            </div>
          </div>

          {/* Right Fitting & Style Room (7 cols) */}
          <div className="rounded-3xl border border-[#E2E8DF] dark:border-[#2E3B32] bg-white dark:bg-[#1B231D] p-6 shadow-sm lg:col-span-7 flex flex-col justify-between">
            <div className="space-y-5">
              {/* Header & Archetypes */}
              <div className="flex flex-col sm:flex-row sm:items-center justify-between border-b border-[#E2E8DF] dark:border-[#2E3B32] pb-4 gap-3">
                <div>
                  <h3 className="text-base font-bold text-[#151C16] dark:text-[#F0F4E8]">
                    Fitting Room Controls
                  </h3>
                  <p className="text-xs text-[#5F7362] dark:text-[#9BAE9A]">
                    Select archetypes or fine-tune individual vector styling layers
                  </p>
                </div>

                {/* Gender Toggle */}
                <div className="flex items-center rounded-xl border border-[#E2E8DF] dark:border-[#2E3B32] bg-[#F6F8F5] dark:bg-[#222B25] p-1 text-xs font-semibold">
                  <button
                    onClick={() => {
                      setGender('male');
                      setHairStyle('male_slick_flick');
                    }}
                    className={`rounded-lg px-3 py-1 transition-all ${
                      gender === 'male'
                        ? 'bg-[#5B8A3C] text-white shadow-xs font-bold'
                        : 'text-[#5F7362] dark:text-[#9BAE9A]'
                    }`}
                  >
                    Male
                  </button>
                  <button
                    onClick={() => {
                      setGender('female');
                      setHairStyle('female_long_wave');
                      setFacialHair('none');
                    }}
                    className={`rounded-lg px-3 py-1 transition-all ${
                      gender === 'female'
                        ? 'bg-[#5B8A3C] text-white shadow-xs font-bold'
                        : 'text-[#5F7362] dark:text-[#9BAE9A]'
                    }`}
                  >
                    Female
                  </button>
                </div>
              </div>

              {/* Archetype Quick Pickers */}
              <div>
                <p className="text-[10.5px] font-bold uppercase tracking-wider text-[#5F7362] dark:text-[#9BAE9A]">
                  Student Archetype Presets
                </p>
                <div className="mt-2 grid grid-cols-2 sm:grid-cols-4 gap-2 text-xs">
                  <button
                    onClick={() => applyArchetype('code_architect')}
                    className="rounded-xl border border-[#E2E8DF] dark:border-[#2E3B32] bg-[#F6F8F5] dark:bg-[#222B25] p-2.5 text-left hover:border-[#5B8A3C] transition-colors"
                  >
                    <p className="font-bold text-[#151C16] dark:text-[#F0F4E8]">Code Architect</p>
                    <p className="text-[10px] text-[#5F7362] dark:text-[#9BAE9A]">Matcha Varsity</p>
                  </button>
                  <button
                    onClick={() => applyArchetype('botanical_scholar')}
                    className="rounded-xl border border-[#E2E8DF] dark:border-[#2E3B32] bg-[#F6F8F5] dark:bg-[#222B25] p-2.5 text-left hover:border-[#5B8A3C] transition-colors"
                  >
                    <p className="font-bold text-[#151C16] dark:text-[#F0F4E8]">Botanical Scholar</p>
                    <p className="text-[10px] text-[#5F7362] dark:text-[#9BAE9A]">Oxford Blazer</p>
                  </button>
                  <button
                    onClick={() => applyArchetype('cyber_engineer')}
                    className="rounded-xl border border-[#E2E8DF] dark:border-[#2E3B32] bg-[#F6F8F5] dark:bg-[#222B25] p-2.5 text-left hover:border-[#5B8A3C] transition-colors"
                  >
                    <p className="font-bold text-[#151C16] dark:text-[#F0F4E8]">Cyber Engineer</p>
                    <p className="text-[10px] text-[#5F7362] dark:text-[#9BAE9A]">Lab Coat & Specs</p>
                  </button>
                  <button
                    onClick={() => applyArchetype('creative_nomad')}
                    className="rounded-xl border border-[#E2E8DF] dark:border-[#2E3B32] bg-[#F6F8F5] dark:bg-[#222B25] p-2.5 text-left hover:border-[#5B8A3C] transition-colors"
                  >
                    <p className="font-bold text-[#151C16] dark:text-[#F0F4E8]">Creative Nomad</p>
                    <p className="text-[10px] text-[#5F7362] dark:text-[#9BAE9A]">Lavender Hoodie</p>
                  </button>
                </div>
              </div>

              {/* Swatch Pickers: Skin, Hair, Outfit, Glasses */}
              <div className="grid grid-cols-1 sm:grid-cols-2 gap-4 text-xs">
                {/* Skin Tone Swatches */}
                <div>
                  <label className="font-semibold text-[#5F7362] dark:text-[#9BAE9A]">
                    Skin Tone Complexion
                  </label>
                  <div className="mt-2 flex items-center gap-2">
                    {['#FDE2D0', '#F0C49F', '#D39D73', '#9D6740', '#633D22'].map((tone) => (
                      <button
                        key={tone}
                        onClick={() => setSkinTone(tone)}
                        className={`h-8 w-8 rounded-full border-2 transition-transform ${
                          skinTone === tone
                            ? 'border-[#5B8A3C] scale-110 shadow-sm'
                            : 'border-transparent hover:scale-105'
                        }`}
                        style={{ backgroundColor: tone }}
                      />
                    ))}
                  </div>
                </div>

                {/* Hair Color Dye */}
                <div>
                  <label className="font-semibold text-[#5F7362] dark:text-[#9BAE9A]">
                    Hair & Beard Dye
                  </label>
                  <div className="mt-2 flex items-center gap-2">
                    {['#2C1D11', '#4A3728', '#8B5A2B', '#E5A65D', '#5B8A3C', '#5856D6'].map((color) => (
                      <button
                        key={color}
                        onClick={() => setHairColor(color)}
                        className={`h-8 w-8 rounded-full border-2 transition-transform ${
                          hairColor === color
                            ? 'border-[#5B8A3C] scale-110 shadow-sm'
                            : 'border-transparent hover:scale-105'
                        }`}
                        style={{ backgroundColor: color }}
                      />
                    ))}
                  </div>
                </div>

                {/* Outfit Selector */}
                <div>
                  <label className="font-semibold text-[#5F7362] dark:text-[#9BAE9A]">
                    Campus Apparel / Outfit
                  </label>
                  <select
                    value={outfit}
                    onChange={(e) => setOutfit(e.target.value)}
                    className="mt-1.5 w-full rounded-xl border border-[#E2E8DF] dark:border-[#2E3B32] bg-[#F6F8F5] dark:bg-[#222B25] p-2.5 text-xs text-[#151C16] dark:text-[#F0F4E8] outline-none focus:border-[#5B8A3C]"
                  >
                    <option value="outfit_varsity_matcha">Matcha Varsity Jacket (Epic)</option>
                    <option value="outfit_oxford_blazer">Oxford Scholar Blazer (Legendary)</option>
                    <option value="outfit_tech_lab_coat">Cybernetics Lab Coat (Legendary)</option>
                    <option value="outfit_hoodie_purple">Lavender Focus Hoodie</option>
                    <option value="outfit_polo_cyan">Electric Cyan Summer Polo</option>
                  </select>
                </div>

                {/* Eyewear Selector */}
                <div>
                  <label className="font-semibold text-[#5F7362] dark:text-[#9BAE9A]">
                    Spectacles & Eyewear
                  </label>
                  <select
                    value={glasses}
                    onChange={(e) => setGlasses(e.target.value)}
                    className="mt-1.5 w-full rounded-xl border border-[#E2E8DF] dark:border-[#2E3B32] bg-[#F6F8F5] dark:bg-[#222B25] p-2.5 text-xs text-[#151C16] dark:text-[#F0F4E8] outline-none focus:border-[#5B8A3C]"
                  >
                    <option value="glasses_round_retro">Round Retro Wireframes</option>
                    <option value="glasses_thick_square">Square Architect Frames</option>
                    <option value="glasses_aviator_dark">Midnight Aviator Shades (VIP)</option>
                    <option value="none">No Eyewear</option>
                  </select>
                </div>

                {/* Facial Hair (Male Only) */}
                <div>
                  <label className="font-semibold text-[#5F7362] dark:text-[#9BAE9A]">
                    Facial Hair (Male Only)
                  </label>
                  <select
                    disabled={gender === 'female'}
                    value={facialHair}
                    onChange={(e) => setFacialHair(e.target.value)}
                    className="mt-1.5 w-full rounded-xl border border-[#E2E8DF] dark:border-[#2E3B32] bg-[#F6F8F5] dark:bg-[#222B25] p-2.5 text-xs text-[#151C16] dark:text-[#F0F4E8] outline-none focus:border-[#5B8A3C] disabled:opacity-50"
                  >
                    <option value="short_beard">Trimmed Executive Beard</option>
                    <option value="classic_mustache">Chevron Mustache</option>
                    <option value="full_scholar_beard">Full Academic Beard</option>
                    <option value="none">Clean Shaven</option>
                  </select>
                </div>

                {/* Expression */}
                <div>
                  <label className="font-semibold text-[#5F7362] dark:text-[#9BAE9A]">
                    Character Expression
                  </label>
                  <select
                    value={expression}
                    onChange={(e) => setExpression(e.target.value as any)}
                    className="mt-1.5 w-full rounded-xl border border-[#E2E8DF] dark:border-[#2E3B32] bg-[#F6F8F5] dark:bg-[#222B25] p-2.5 text-xs text-[#151C16] dark:text-[#F0F4E8] outline-none focus:border-[#5B8A3C]"
                  >
                    <option value="smile">Joyful Scholar (Smile)</option>
                    <option value="focused">Sprint Focus (Determined)</option>
                    <option value="wink">Playful Wink & Spark</option>
                  </select>
                </div>
              </div>
            </div>

            <div className="mt-6 flex items-center justify-between border-t border-[#E2E8DF] dark:border-[#2E3B32] pt-4">
              <span className="text-xs text-[#5F7362] dark:text-[#9BAE9A]">
                Synchronized with Syncra Mobile Flutter Client
              </span>
              <button
                onClick={() => {
                  setFormData({
                    title: '',
                    category: 'outfit',
                    assetKey: '',
                    sparksCost: 150,
                    forGender: 'all',
                    rarity: 'epic',
                    isDefaultUnlocked: false,
                    isPaywallExclusive: false,
                  });
                  setIsAddModalOpen(true);
                }}
                className="flex items-center gap-2 rounded-xl bg-[#5B8A3C] px-4 py-2 text-xs font-bold text-white hover:bg-[#4d7532] transition-colors shadow-sm"
              >
                <Plus className="h-4 w-4" />
                <span>Publish New Asset Drop</span>
              </button>
            </div>
          </div>
        </div>

        {/* Asset Drops Catalog Grid */}
        <div className="space-y-4">
          <div className="flex flex-col sm:flex-row items-stretch sm:items-center justify-between gap-4 rounded-2xl border border-[#E2E8DF] dark:border-[#2E3B32] bg-white dark:bg-[#1B231D] p-4 shadow-sm">
            <div className="relative flex-1">
              <Search className="absolute left-3.5 top-1/2 h-4 w-4 -translate-y-1/2 text-[#5F7362] dark:text-[#9BAE9A]" />
              <input
                type="text"
                value={search}
                onChange={(e) => setSearch(e.target.value)}
                placeholder="Search avatar asset catalog by title, key, or category..."
                className="w-full rounded-xl border border-[#E2E8DF] dark:border-[#2E3B32] bg-[#F6F8F5] dark:bg-[#222B25] pl-10 pr-4 py-2.5 text-xs text-[#151C16] dark:text-[#F0F4E8] placeholder-[#5F7362]/60 dark:placeholder-[#9BAE9A]/60 outline-none transition-all focus:border-[#5B8A3C]"
              />
            </div>

            <select
              value={categoryFilter}
              onChange={(e) => setCategoryFilter(e.target.value)}
              className="h-10 rounded-xl border border-[#E2E8DF] dark:border-[#2E3B32] bg-[#F6F8F5] dark:bg-[#222B25] px-3 text-xs font-semibold text-[#151C16] dark:text-[#F0F4E8] outline-none focus:border-[#5B8A3C]"
            >
              <option value="All">All Categories</option>
              <option value="hair">Hair Styles</option>
              <option value="outfit">Outfits</option>
              <option value="facial_hair">Facial Hair</option>
              <option value="glasses">Eyewear</option>
            </select>
          </div>

          <div className="grid grid-cols-1 sm:grid-cols-2 md:grid-cols-3 lg:grid-cols-4 gap-4">
            {filteredAssets.map((asset) => (
              <div
                key={asset.id}
                className="rounded-2xl border border-[#E2E8DF] dark:border-[#2E3B32] bg-white dark:bg-[#1B231D] p-4 shadow-sm flex flex-col justify-between hover:border-[#5B8A3C] transition-all"
              >
                <div>
                  <div className="flex items-center justify-between border-b border-[#E2E8DF] dark:border-[#2E3B32] pb-2.5">
                    <span className="text-[10.5px] font-bold uppercase tracking-wider text-[#5B8A3C] dark:text-[#8EB665]">
                      {asset.category}
                    </span>
                    <div className="flex items-center gap-1">
                      <button
                        onClick={() => {
                          setSelectedAsset(asset);
                          setFormData({
                            title: asset.title,
                            category: asset.category,
                            assetKey: asset.assetKey,
                            sparksCost: asset.sparksCost,
                            forGender: asset.forGender,
                            rarity: asset.rarity,
                            isDefaultUnlocked: asset.isDefaultUnlocked,
                            isPaywallExclusive: asset.isPaywallExclusive,
                          });
                          setIsEditModalOpen(true);
                        }}
                        className="rounded-lg p-1 text-[#5F7362] dark:text-[#9BAE9A] hover:text-[#5B8A3C]"
                        title="Edit Asset"
                      >
                        <Edit className="h-3.5 w-3.5" />
                      </button>
                      <button
                        onClick={() => handleDeleteAsset(asset.id)}
                        className="rounded-lg p-1 text-[#5F7362] dark:text-[#9BAE9A] hover:text-[#FF453A]"
                        title="Delete Asset"
                      >
                        <Trash2 className="h-3.5 w-3.5" />
                      </button>
                    </div>
                  </div>

                  <h4 className="mt-2.5 text-xs font-bold text-[#151C16] dark:text-[#F0F4E8]">
                    {asset.title}
                  </h4>
                  <p className="text-[11px] text-[#5F7362] dark:text-[#9BAE9A] font-mono">
                    {asset.assetKey}
                  </p>
                </div>

                <div className="mt-4 border-t border-[#E2E8DF] dark:border-[#2E3B32] pt-2.5 flex items-center justify-between text-xs">
                  <span className="font-bold text-[#FF9500]">
                    {asset.isDefaultUnlocked ? 'Free Tier' : `${asset.sparksCost} Sparks`}
                  </span>
                  <span className="rounded-md bg-[#F6F8F5] dark:bg-[#222B25] px-2 py-0.5 text-[10.5px] font-semibold text-[#5F7362] dark:text-[#9BAE9A] capitalize">
                    {asset.rarity}
                  </span>
                </div>
              </div>
            ))}
          </div>
        </div>

        {/* Modal: Add or Edit Asset Drop */}
        {(isAddModalOpen || isEditModalOpen) && (
          <div className="fixed inset-0 z-50 flex items-center justify-center bg-black/50 p-4 backdrop-blur-xs">
            <div className="w-full max-w-md rounded-3xl border border-[#E2E8DF] dark:border-[#2E3B32] bg-white dark:bg-[#1B231D] p-6 shadow-xl">
              <div className="flex items-center justify-between border-b border-[#E2E8DF] dark:border-[#2E3B32] pb-3">
                <h3 className="text-base font-bold text-[#151C16] dark:text-[#F0F4E8]">
                  {isEditModalOpen ? 'Edit Avatar Asset' : 'Publish Avatar Asset Drop'}
                </h3>
                <button
                  onClick={() => {
                    setIsAddModalOpen(false);
                    setIsEditModalOpen(false);
                  }}
                  className="rounded-lg p-1 text-[#5F7362] dark:text-[#9BAE9A]"
                >
                  <X className="h-4 w-4" />
                </button>
              </div>

              <form onSubmit={handleSaveAsset} className="mt-4 space-y-4 text-xs">
                <div>
                  <label className="font-semibold text-[#5F7362] dark:text-[#9BAE9A]">Asset Name</label>
                  <input
                    type="text"
                    required
                    value={formData.title}
                    onChange={(e) => setFormData({ ...formData, title: e.target.value })}
                    className="mt-1.5 w-full rounded-xl border border-[#E2E8DF] dark:border-[#2E3B32] bg-[#F6F8F5] dark:bg-[#222B25] p-2.5 text-xs text-[#151C16] dark:text-[#F0F4E8] outline-none focus:border-[#5B8A3C]"
                  />
                </div>

                <div className="grid grid-cols-2 gap-3">
                  <div>
                    <label className="font-semibold text-[#5F7362] dark:text-[#9BAE9A]">Category</label>
                    <select
                      value={formData.category}
                      onChange={(e) =>
                        setFormData({
                          ...formData,
                          category: e.target.value as AvatarAssetDTO['category'],
                        })
                      }
                      className="mt-1.5 w-full rounded-xl border border-[#E2E8DF] dark:border-[#2E3B32] bg-[#F6F8F5] dark:bg-[#222B25] p-2.5 text-xs text-[#151C16] dark:text-[#F0F4E8] outline-none focus:border-[#5B8A3C]"
                    >
                      <option value="outfit">Outfit</option>
                      <option value="hair">Hair Style</option>
                      <option value="facial_hair">Facial Hair</option>
                      <option value="glasses">Glasses</option>
                    </select>
                  </div>

                  <div>
                    <label className="font-semibold text-[#5F7362] dark:text-[#9BAE9A]">Price (Sparks)</label>
                    <input
                      type="number"
                      required
                      min={0}
                      value={formData.sparksCost}
                      onChange={(e) =>
                        setFormData({ ...formData, sparksCost: parseInt(e.target.value) || 0 })
                      }
                      className="mt-1.5 w-full rounded-xl border border-[#E2E8DF] dark:border-[#2E3B32] bg-[#F6F8F5] dark:bg-[#222B25] p-2.5 text-xs text-[#151C16] dark:text-[#F0F4E8] outline-none focus:border-[#5B8A3C]"
                    />
                  </div>
                </div>

                <div className="grid grid-cols-2 gap-3">
                  <div>
                    <label className="font-semibold text-[#5F7362] dark:text-[#9BAE9A]">Gender Filter</label>
                    <select
                      value={formData.forGender}
                      onChange={(e) =>
                        setFormData({
                          ...formData,
                          forGender: e.target.value as AvatarAssetDTO['forGender'],
                        })
                      }
                      className="mt-1.5 w-full rounded-xl border border-[#E2E8DF] dark:border-[#2E3B32] bg-[#F6F8F5] dark:bg-[#222B25] p-2.5 text-xs text-[#151C16] dark:text-[#F0F4E8] outline-none focus:border-[#5B8A3C]"
                    >
                      <option value="all">Unisex (All)</option>
                      <option value="male">Male Only</option>
                      <option value="female">Female Only</option>
                    </select>
                  </div>

                  <div>
                    <label className="font-semibold text-[#5F7362] dark:text-[#9BAE9A]">Rarity Tier</label>
                    <select
                      value={formData.rarity}
                      onChange={(e) =>
                        setFormData({
                          ...formData,
                          rarity: e.target.value as AvatarAssetDTO['rarity'],
                        })
                      }
                      className="mt-1.5 w-full rounded-xl border border-[#E2E8DF] dark:border-[#2E3B32] bg-[#F6F8F5] dark:bg-[#222B25] p-2.5 text-xs text-[#151C16] dark:text-[#F0F4E8] outline-none focus:border-[#5B8A3C]"
                    >
                      <option value="common">Common</option>
                      <option value="rare">Rare</option>
                      <option value="epic">Epic</option>
                      <option value="legendary">Legendary</option>
                    </select>
                  </div>
                </div>

                <div className="flex items-center gap-6 pt-1">
                  <label className="flex items-center gap-2 cursor-pointer font-semibold text-[#151C16] dark:text-[#F0F4E8]">
                    <input
                      type="checkbox"
                      checked={formData.isDefaultUnlocked}
                      onChange={(e) =>
                        setFormData({ ...formData, isDefaultUnlocked: e.target.checked })
                      }
                      className="rounded border-[#E2E8DF] text-[#5B8A3C]"
                    />
                    <span>Free Default Unlock</span>
                  </label>

                  <label className="flex items-center gap-2 cursor-pointer font-semibold text-[#151C16] dark:text-[#F0F4E8]">
                    <input
                      type="checkbox"
                      checked={formData.isPaywallExclusive}
                      onChange={(e) =>
                        setFormData({ ...formData, isPaywallExclusive: e.target.checked })
                      }
                      className="rounded border-[#E2E8DF] text-[#5856D6]"
                    />
                    <span>Pro VIP Exclusive</span>
                  </label>
                </div>

                <div className="flex items-center justify-end gap-3 border-t border-[#E2E8DF] dark:border-[#2E3B32] pt-4">
                  <button
                    type="button"
                    onClick={() => {
                      setIsAddModalOpen(false);
                      setIsEditModalOpen(false);
                    }}
                    className="rounded-xl border border-[#E2E8DF] dark:border-[#2E3B32] px-4 py-2 text-xs font-semibold text-[#5F7362] dark:text-[#9BAE9A]"
                  >
                    Cancel
                  </button>
                  <button
                    type="submit"
                    className="rounded-xl bg-[#5B8A3C] px-5 py-2 text-xs font-bold text-white hover:bg-[#4d7532] transition-colors shadow-sm"
                  >
                    {isEditModalOpen ? 'Save Asset Changes' : 'Publish Asset Drop'}
                  </button>
                </div>
              </form>
            </div>
          </div>
        )}
      </div>
    </AdminShell>
  );
}
