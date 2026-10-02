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
  Eye,
  Shirt,
  Scissors,
  Smile,
  Glasses,
  Trash2,
  RefreshCw,
  X,
  Play,
  CheckCircle2,
  Lock,
} from 'lucide-react';

export default function AvatarStudioPage() {
  const [assets, setAssets] = useState<AvatarAssetDTO[]>([]);
  const [loading, setLoading] = useState(true);
  const [search, setSearch] = useState('');
  const [categoryFilter, setCategoryFilter] = useState('All');
  const [rarityFilter, setRarityFilter] = useState('All');
  const [genderFilter, setGenderFilter] = useState('All');

  // Interactive Live Vector Avatar Canvas State
  const [previewGender, setPreviewGender] = useState<'male' | 'female'>('male');
  const [previewSkin, setPreviewSkin] = useState('#F0C49F');
  const [previewHairStyle, setPreviewHairStyle] = useState('male_slick_flick');
  const [previewHairColor, setPreviewHairColor] = useState('#2C1D11');
  const [previewFacialHair, setPreviewFacialHair] = useState('short_beard');
  const [previewGlasses, setPreviewGlasses] = useState('glasses_round_retro');
  const [previewOutfit, setPreviewOutfit] = useState('outfit_varsity_matcha');

  // Modals
  const [isAddModalOpen, setIsAddModalOpen] = useState(false);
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
      const params = new URLSearchParams();
      if (search) params.append('search', search);
      if (categoryFilter !== 'All') params.append('category', categoryFilter);
      if (rarityFilter !== 'All') params.append('rarity', rarityFilter);
      if (genderFilter !== 'All') params.append('gender', genderFilter);

      const res = await fetch(`/api/admin/avatar?${params.toString()}`);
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
  }, [categoryFilter, rarityFilter, genderFilter]);

  const handleSearchSubmit = (e: React.FormEvent) => {
    e.preventDefault();
    fetchAssets();
  };

  const handleCreateAsset = async (e: React.FormEvent) => {
    e.preventDefault();
    try {
      const res = await fetch('/api/admin/avatar', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify(formData),
      });
      const json = await res.json();
      if (json.success) {
        setAssets((prev) => [json.data, ...prev]);
        setIsAddModalOpen(false);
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
      }
    } catch (err) {
      console.error('Error creating avatar asset', err);
    }
  };

  const handleDeleteAsset = async (id: string) => {
    if (!window.confirm('Delete this vector asset drop?')) return;
    try {
      const res = await fetch(`/api/admin/avatar?id=${id}`, {
        method: 'DELETE',
      });
      const json = await res.json();
      if (json.success) {
        setAssets((prev) => prev.filter((a) => a.id !== id));
      }
    } catch (err) {
      console.error('Error deleting asset', err);
    }
  };

  const handleEquipOnCanvas = (asset: AvatarAssetDTO) => {
    if (asset.category === 'hair') {
      setPreviewHairStyle(asset.assetKey);
    } else if (asset.category === 'facial_hair') {
      setPreviewFacialHair(asset.assetKey);
    } else if (asset.category === 'glasses') {
      setPreviewGlasses(asset.assetKey);
    } else if (asset.category === 'outfit') {
      setPreviewOutfit(asset.assetKey);
    }
  };

  // KPIs
  const totalAssets = assets.length;
  const rareCount = assets.filter((a) => a.rarity === 'rare' || a.rarity === 'epic' || a.rarity === 'legendary').length;
  const totalEquipped = assets.reduce((sum, a) => sum + a.equipCount, 0);

  const skinTones = [
    { name: 'Light', hex: '#FBD3B6' },
    { name: 'Fair', hex: '#F0C49F' },
    { name: 'Warm', hex: '#D79C70' },
    { name: 'Tan', hex: '#A86D43' },
    { name: 'Deep', hex: '#63422B' },
  ];

  const hairColors = [
    { name: 'Matcha Jade', hex: '#5B8A3C' },
    { name: 'Espresso', hex: '#2C1D11' },
    { name: 'Obsidian', hex: '#121212' },
    { name: 'Amber', hex: '#A65E24' },
    { name: 'Silver', hex: '#A0A0A0' },
  ];

  return (
    <AdminShell>
      <div className="space-y-6">
        {/* Header */}
        <div className="flex flex-col gap-4 sm:flex-row sm:items-center sm:justify-between">
          <div>
            <h1 className="font-bubble text-2xl font-bold tracking-tight text-[#F0F4E8] sm:text-3xl">
              Avatar Studio & Asset Drops
            </h1>
            <p className="text-xs text-[#9BAE9A]">
              Vector customization engine, layered asset catalog, rarity drop rates, and real-time canvas preview.
            </p>
          </div>
          <div className="flex items-center gap-3">
            <button
              onClick={() => fetchAssets()}
              className="flex items-center gap-2 rounded-xl border border-[#2E3B32] bg-[#1B231D] px-3.5 py-2 text-xs font-semibold text-[#9BAE9A] hover:text-[#F0F4E8]"
            >
              <RefreshCw className={`h-3.5 w-3.5 ${loading ? 'animate-spin' : ''}`} />
              <span>Refresh</span>
            </button>
            <button
              onClick={() => setIsAddModalOpen(true)}
              className="flex items-center gap-2 rounded-xl bg-[#8EB665] px-4 py-2 text-xs font-bold text-[#131715] shadow-md shadow-[#8EB665]/20 hover:bg-[#7ea457]"
            >
              <Plus className="h-4 w-4" />
              <span>Deploy Asset Drop</span>
            </button>
          </div>
        </div>

        {/* KPIs */}
        <div className="grid grid-cols-1 gap-4 sm:grid-cols-3">
          <MetricCard
            title="Total Vector Assets"
            value={totalAssets.toString()}
            subtitle="Layered customization elements"
            icon={Palette}
            badge="Engine Ready"
            badgeType="neutral"
          />
          <MetricCard
            title="Rare & Legendary Drops"
            value={rareCount.toString()}
            subtitle="Exclusive tier asset catalog"
            icon={Sparkles}
            badge="High Engagement"
            badgeType="positive"
          />
          <MetricCard
            title="Total Scholar Equips"
            value={totalEquipped.toLocaleString()}
            subtitle="Active student loadouts"
            icon={Shirt}
            badge="+42% this week"
            badgeType="positive"
          />
        </div>

        {/* Two Column Layout: Left (Live Preview Canvas), Right (Asset Catalog) */}
        <div className="grid grid-cols-1 gap-6 lg:grid-cols-12">
          {/* Left Column: Live Canvas & Swatches (5 Cols) */}
          <div className="lg:col-span-5 space-y-4">
            <div className="rounded-2xl border border-[#2E3B32] bg-[#1B231D] p-5 shadow-sm">
              <div className="flex items-center justify-between border-b border-[#2E3B32] pb-3">
                <div className="flex items-center gap-2">
                  <Palette className="h-4 w-4 text-[#8EB665]" />
                  <h2 className="font-bubble text-base font-bold text-[#F0F4E8]">Interactive Vector Canvas</h2>
                </div>
                <div className="flex items-center rounded-xl bg-[#131715] p-1 border border-[#2E3B32]">
                  <button
                    onClick={() => {
                      setPreviewGender('male');
                      setPreviewHairStyle('male_slick_flick');
                      setPreviewFacialHair('short_beard');
                    }}
                    className={`rounded-lg px-2.5 py-1 text-[11px] font-bold transition-all ${
                      previewGender === 'male' ? 'bg-[#8EB665] text-[#131715]' : 'text-[#9BAE9A]'
                    }`}
                  >
                    Male
                  </button>
                  <button
                    onClick={() => {
                      setPreviewGender('female');
                      setPreviewHairStyle('female_long_wave');
                      setPreviewFacialHair('none');
                    }}
                    className={`rounded-lg px-2.5 py-1 text-[11px] font-bold transition-all ${
                      previewGender === 'female' ? 'bg-[#8EB665] text-[#131715]' : 'text-[#9BAE9A]'
                    }`}
                  >
                    Female
                  </button>
                </div>
              </div>

              {/* Vector Avatar Rendering SVG Box */}
              <div className="mt-4 flex flex-col items-center justify-center rounded-2xl border border-[#2E3B32] bg-[#131715] p-6 shadow-inner relative overflow-hidden">
                <div className="relative h-64 w-64 flex items-center justify-center">
                  <svg viewBox="0 0 200 200" className="h-full w-full">
                    {/* Background Glow */}
                    <circle cx="100" cy="100" r="90" fill="#222B25" />
                    <circle cx="100" cy="100" r="75" fill="#1B231D" stroke="#2E3B32" strokeWidth="2" />

                    {/* Body & Shoulders / Outfit */}
                    {previewOutfit === 'outfit_varsity_matcha' ? (
                      <g>
                        <path d="M 45 190 C 45 145, 155 145, 155 190 Z" fill="#5B8A3C" stroke="#2E3B32" strokeWidth="3" />
                        <path d="M 85 145 L 85 190" stroke="#E8F2D8" strokeWidth="4" />
                        <path d="M 115 145 L 115 190" stroke="#E8F2D8" strokeWidth="4" />
                        {/* Varsity Patch */}
                        <circle cx="70" cy="165" r="7" fill="#E8F2D8" />
                        <text x="67" y="169" fontSize="9" fontWeight="bold" fill="#5B8A3C">S</text>
                      </g>
                    ) : previewOutfit === 'outfit_striped_jersey' ? (
                      <g>
                        <path d="M 45 190 C 45 145, 155 145, 155 190 Z" fill="#E63946" stroke="#2E3B32" strokeWidth="3" />
                        <line x1="60" y1="145" x2="60" y2="190" stroke="#FFFFFF" strokeWidth="4" />
                        <line x1="80" y1="145" x2="80" y2="190" stroke="#FFFFFF" strokeWidth="4" />
                        <line x1="120" y1="145" x2="120" y2="190" stroke="#FFFFFF" strokeWidth="4" />
                        <line x1="140" y1="145" x2="140" y2="190" stroke="#FFFFFF" strokeWidth="4" />
                      </g>
                    ) : previewOutfit === 'outfit_hoodie_purple' ? (
                      <g>
                        <path d="M 45 190 C 45 145, 155 145, 155 190 Z" fill="#7B2CBF" stroke="#2E3B32" strokeWidth="3" />
                        <path d="M 75 145 Q 100 170 125 145" fill="none" stroke="#9D4EDD" strokeWidth="6" strokeLinecap="round" />
                      </g>
                    ) : (
                      /* Cyan Polo */
                      <g>
                        <path d="M 45 190 C 45 145, 155 145, 155 190 Z" fill="#00B4D8" stroke="#2E3B32" strokeWidth="3" />
                        <polygon points="100,145 88,160 100,175 112,160" fill="#90E0EF" />
                      </g>
                    )}

                    {/* Neck */}
                    <rect x="86" y="125" width="28" height="25" rx="6" fill={previewSkin} />

                    {/* Head / Face */}
                    <ellipse cx="100" cy="95" rx="42" ry="46" fill={previewSkin} />

                    {/* Ears */}
                    <circle cx="58" cy="95" r="8" fill={previewSkin} />
                    <circle cx="142" cy="95" r="8" fill={previewSkin} />

                    {/* Eyes */}
                    <ellipse cx="85" cy="92" rx="4.5" ry="5.5" fill="#131715" />
                    <circle cx="86.5" cy="90.5" r="1.5" fill="#FFFFFF" />
                    <ellipse cx="115" cy="92" rx="4.5" ry="5.5" fill="#131715" />
                    <circle cx="116.5" cy="90.5" r="1.5" fill="#FFFFFF" />

                    {/* Eyebrows */}
                    <path d="M 77 82 Q 85 78 93 83" fill="none" stroke={previewHairColor} strokeWidth="3" strokeLinecap="round" />
                    <path d="M 107 83 Q 115 78 123 82" fill="none" stroke={previewHairColor} strokeWidth="3" strokeLinecap="round" />

                    {/* Nose */}
                    <path d="M 98 94 Q 100 102 103 102" fill="none" stroke="#C47A47" strokeWidth="2.5" strokeLinecap="round" />

                    {/* Mouth / Smile */}
                    <path d="M 90 114 Q 100 124 110 114" fill="none" stroke="#A84C32" strokeWidth="2.5" strokeLinecap="round" />

                    {/* Facial Hair (Male Only) */}
                    {previewGender === 'male' && previewFacialHair === 'short_beard' && (
                      <path d="M 70 105 Q 100 144 130 105 Q 100 135 70 105 Z" fill={previewHairColor} opacity="0.9" />
                    )}
                    {previewGender === 'male' && previewFacialHair === 'classic_mustache' && (
                      <path d="M 86 108 Q 100 102 114 108 Q 100 114 86 108 Z" fill={previewHairColor} />
                    )}
                    {previewGender === 'male' && previewFacialHair === 'goatee' && (
                      <ellipse cx="100" cy="120" rx="8" ry="6" fill={previewHairColor} />
                    )}

                    {/* Glasses */}
                    {previewGlasses === 'glasses_round_retro' && (
                      <g>
                        <circle cx="85" cy="92" r="14" fill="none" stroke="#F0F4E8" strokeWidth="2.5" />
                        <circle cx="115" cy="92" r="14" fill="none" stroke="#F0F4E8" strokeWidth="2.5" />
                        <line x1="99" y1="92" x2="101" y2="92" stroke="#F0F4E8" strokeWidth="2.5" />
                      </g>
                    )}
                    {previewGlasses === 'glasses_thick_square' && (
                      <g>
                        <rect x="71" y="79" width="26" height="24" rx="4" fill="none" stroke="#131715" strokeWidth="3.5" />
                        <rect x="103" y="79" width="26" height="24" rx="4" fill="none" stroke="#131715" strokeWidth="3.5" />
                        <line x1="97" y1="90" x2="103" y2="90" stroke="#131715" strokeWidth="3.5" />
                      </g>
                    )}

                    {/* Hair Layers */}
                    {previewHairStyle === 'male_slick_flick' && (
                      <path d="M 58 85 C 55 45, 145 45, 142 85 C 130 60, 70 60, 58 85 Z" fill={previewHairColor} />
                    )}
                    {previewHairStyle === 'male_afro_curly' && (
                      <path d="M 52 90 C 40 40, 160 40, 148 90 C 135 48, 65 48, 52 90 Z" fill={previewHairColor} />
                    )}
                    {previewHairStyle === 'female_long_wave' && (
                      <g>
                        <path d="M 55 90 C 45 40, 155 40, 145 90 C 135 55, 65 55, 55 90 Z" fill={previewHairColor} />
                        <path d="M 56 85 C 45 120, 50 170, 65 175 C 55 140, 60 100, 65 85 Z" fill={previewHairColor} />
                        <path d="M 144 85 C 155 120, 150 170, 135 175 C 145 140, 140 100, 135 85 Z" fill={previewHairColor} />
                      </g>
                    )}
                    {previewHairStyle === 'female_long_locks' && (
                      <g>
                        <path d="M 54 85 C 45 35, 155 35, 146 85 C 130 50, 70 50, 54 85 Z" fill={previewHairColor} />
                        <path d="M 50 85 L 50 165 C 55 175, 65 160, 65 140 L 65 85 Z" fill={previewHairColor} />
                        <path d="M 150 85 L 150 165 C 145 175, 135 160, 135 140 L 135 85 Z" fill={previewHairColor} />
                      </g>
                    )}
                  </svg>
                </div>

                <div className="mt-2 text-center">
                  <p className="font-bubble text-sm font-bold text-[#F0F4E8]">Syncra Vector Rig v2.0</p>
                  <p className="text-[10px] text-[#8EB665]">60 FPS Micro-Animation Ready</p>
                </div>
              </div>

              {/* Swatches Controls */}
              <div className="mt-4 space-y-3 text-xs">
                {/* Skin Swatches */}
                <div>
                  <span className="text-[11px] font-bold text-[#9BAE9A]">Skin Tone:</span>
                  <div className="mt-1.5 flex gap-2">
                    {skinTones.map((tone) => (
                      <button
                        key={tone.name}
                        onClick={() => setPreviewSkin(tone.hex)}
                        className={`h-7 w-7 rounded-full border-2 transition-all ${
                          previewSkin === tone.hex ? 'border-[#8EB665] scale-110' : 'border-[#2E3B32]'
                        }`}
                        style={{ backgroundColor: tone.hex }}
                        title={tone.name}
                      />
                    ))}
                  </div>
                </div>

                {/* Hair Color Swatches */}
                <div>
                  <span className="text-[11px] font-bold text-[#9BAE9A]">Hair Color Dye:</span>
                  <div className="mt-1.5 flex gap-2">
                    {hairColors.map((color) => (
                      <button
                        key={color.name}
                        onClick={() => setPreviewHairColor(color.hex)}
                        className={`h-7 w-7 rounded-full border-2 transition-all ${
                          previewHairColor === color.hex ? 'border-[#8EB665] scale-110' : 'border-[#2E3B32]'
                        }`}
                        style={{ backgroundColor: color.hex }}
                        title={color.name}
                      />
                    ))}
                  </div>
                </div>
              </div>
            </div>
          </div>

          {/* Right Column: Asset Drops Catalog Table (7 Cols) */}
          <div className="lg:col-span-7 space-y-4">
            {/* Filter Bar */}
            <div className="rounded-2xl border border-[#2E3B32] bg-[#1B231D] p-4 shadow-sm">
              <div className="flex flex-col gap-3 sm:flex-row sm:items-center sm:justify-between">
                <form onSubmit={handleSearchSubmit} className="relative flex-1">
                  <Search className="absolute left-3.5 top-1/2 h-4 w-4 -translate-y-1/2 text-[#9BAE9A]" />
                  <input
                    type="text"
                    placeholder="Search vector assets..."
                    value={search}
                    onChange={(e) => setSearch(e.target.value)}
                    className="w-full rounded-xl border border-[#2E3B32] bg-[#131715] py-2 pl-9 pr-3 text-xs text-[#F0F4E8] placeholder-[#9BAE9A]/60 focus:border-[#8EB665] focus:outline-none"
                  />
                </form>

                <div className="flex flex-wrap gap-2">
                  <select
                    value={categoryFilter}
                    onChange={(e) => setCategoryFilter(e.target.value)}
                    className="rounded-xl border border-[#2E3B32] bg-[#131715] px-2.5 py-1.5 text-xs text-[#F0F4E8] focus:border-[#8EB665] focus:outline-none"
                  >
                    <option value="All">All Categories</option>
                    <option value="hair">Hair</option>
                    <option value="facial_hair">Facial Hair</option>
                    <option value="glasses">Glasses</option>
                    <option value="outfit">Outfits</option>
                  </select>

                  <select
                    value={rarityFilter}
                    onChange={(e) => setRarityFilter(e.target.value)}
                    className="rounded-xl border border-[#2E3B32] bg-[#131715] px-2.5 py-1.5 text-xs text-[#F0F4E8] focus:border-[#8EB665] focus:outline-none"
                  >
                    <option value="All">All Rarities</option>
                    <option value="common">Common</option>
                    <option value="rare">Rare</option>
                    <option value="epic">Epic</option>
                    <option value="legendary">Legendary</option>
                  </select>
                </div>
              </div>
            </div>

            {/* Assets Table */}
            <div className="overflow-hidden rounded-2xl border border-[#2E3B32] bg-[#1B231D] shadow-sm">
              <div className="overflow-x-auto max-h-[520px]">
                <table className="w-full text-left text-xs">
                  <thead className="sticky top-0 z-10 border-b border-[#2E3B32] bg-[#131715] text-[11px] font-semibold uppercase tracking-wider text-[#9BAE9A]">
                    <tr>
                      <th className="px-4 py-3">Asset</th>
                      <th className="px-4 py-3">Category & Target</th>
                      <th className="px-4 py-3">Rarity</th>
                      <th className="px-4 py-3">Cost</th>
                      <th className="px-4 py-3">Equips</th>
                      <th className="px-4 py-3 text-right">Actions</th>
                    </tr>
                  </thead>
                  <tbody className="divide-y divide-[#2E3B32]/60">
                    {assets.map((asset) => (
                      <tr
                        key={asset.id}
                        className="group transition-colors hover:bg-[#222B25]/60"
                      >
                        <td className="px-4 py-3">
                          <p className="font-bold text-[#F0F4E8]">{asset.title}</p>
                          <p className="font-mono text-[10.5px] text-[#8EB665]">{asset.assetKey}</p>
                        </td>

                        <td className="px-4 py-3">
                          <span className="rounded-lg border border-[#2E3B32] bg-[#131715] px-2 py-0.5 text-[10.5px] font-medium text-[#F0F4E8] capitalize">
                            {asset.category} ({asset.forGender})
                          </span>
                        </td>

                        <td className="px-4 py-3">
                          <span
                            className={`rounded-full px-2 py-0.5 text-[10px] font-bold uppercase ${
                              asset.rarity === 'legendary'
                                ? 'bg-[#FFD60A]/15 text-[#FFD60A]'
                                : asset.rarity === 'epic'
                                ? 'bg-[#BF5AF2]/15 text-[#BF5AF2]'
                                : asset.rarity === 'rare'
                                ? 'bg-[#64D2FF]/15 text-[#64D2FF]'
                                : 'bg-[#9BAE9A]/15 text-[#9BAE9A]'
                            }`}
                          >
                            {asset.rarity}
                          </span>
                        </td>

                        <td className="px-4 py-3">
                          <span className="font-bold text-[#F0F4E8]">
                            {asset.sparksCost > 0 ? `${asset.sparksCost} S` : 'Free'}
                          </span>
                        </td>

                        <td className="px-4 py-3">
                          <span className="text-[#9BAE9A]">{asset.equipCount}</span>
                        </td>

                        <td className="px-4 py-3 text-right">
                          <div className="flex items-center justify-end gap-1.5">
                            <button
                              onClick={() => handleEquipOnCanvas(asset)}
                              className="rounded-lg border border-[#8EB665] bg-[#8EB665]/10 px-2.5 py-1 text-[10.5px] font-bold text-[#8EB665] hover:bg-[#8EB665] hover:text-[#131715]"
                              title="Test on Avatar Canvas"
                            >
                              Equip
                            </button>
                            <button
                              onClick={() => handleDeleteAsset(asset.id)}
                              className="rounded-lg border border-[#2E3B32] p-1 text-[#FF453A] hover:border-[#FF453A]"
                              title="Delete Asset Drop"
                            >
                              <Trash2 className="h-3.5 w-3.5" />
                            </button>
                          </div>
                        </td>
                      </tr>
                    ))}
                  </tbody>
                </table>
              </div>
            </div>
          </div>
        </div>

        {/* Add Asset Modal */}
        {isAddModalOpen && (
          <div className="fixed inset-0 z-50 flex items-center justify-center bg-black/60 backdrop-blur-sm p-4">
            <div className="w-full max-w-md rounded-2xl border border-[#2E3B32] bg-[#1B231D] p-6 shadow-2xl">
              <div className="flex items-center justify-between border-b border-[#2E3B32] pb-4">
                <h3 className="font-bubble text-base font-bold text-[#F0F4E8]">
                  Deploy Avatar Asset Drop
                </h3>
                <button
                  onClick={() => setIsAddModalOpen(false)}
                  className="rounded-lg border border-[#2E3B32] p-1 text-[#9BAE9A] hover:text-[#F0F4E8]"
                >
                  <X className="h-4 w-4" />
                </button>
              </div>

              <form onSubmit={handleCreateAsset} className="mt-4 space-y-3.5">
                <div>
                  <label className="block text-[11px] font-semibold text-[#9BAE9A]">Asset Name</label>
                  <input
                    type="text"
                    placeholder="e.g. Cyberpunk Neon Aviators"
                    value={formData.title}
                    onChange={(e) => setFormData({ ...formData, title: e.target.value })}
                    className="mt-1 w-full rounded-xl border border-[#2E3B32] bg-[#131715] px-3 py-2 text-xs text-[#F0F4E8] focus:border-[#8EB665] focus:outline-none"
                    required
                  />
                </div>

                <div>
                  <label className="block text-[11px] font-semibold text-[#9BAE9A]">Asset Key Identifier</label>
                  <input
                    type="text"
                    placeholder="e.g. glasses_cyberpunk_neon"
                    value={formData.assetKey}
                    onChange={(e) => setFormData({ ...formData, assetKey: e.target.value })}
                    className="mt-1 w-full rounded-xl border border-[#2E3B32] bg-[#131715] px-3 py-2 text-xs text-[#F0F4E8] font-mono focus:border-[#8EB665] focus:outline-none"
                    required
                  />
                </div>

                <div className="grid grid-cols-2 gap-3">
                  <div>
                    <label className="block text-[11px] font-semibold text-[#9BAE9A]">Category</label>
                    <select
                      value={formData.category}
                      onChange={(e) => setFormData({ ...formData, category: e.target.value as any })}
                      className="mt-1 w-full rounded-xl border border-[#2E3B32] bg-[#131715] px-3 py-2 text-xs text-[#F0F4E8] focus:border-[#8EB665] focus:outline-none"
                    >
                      <option value="outfit">Outfit</option>
                      <option value="hair">Hair</option>
                      <option value="facial_hair">Facial Hair</option>
                      <option value="glasses">Glasses</option>
                      <option value="brows">Eyebrows</option>
                      <option value="mouth">Mouth</option>
                    </select>
                  </div>
                  <div>
                    <label className="block text-[11px] font-semibold text-[#9BAE9A]">Rarity Tier</label>
                    <select
                      value={formData.rarity}
                      onChange={(e) => setFormData({ ...formData, rarity: e.target.value as any })}
                      className="mt-1 w-full rounded-xl border border-[#2E3B32] bg-[#131715] px-3 py-2 text-xs text-[#F0F4E8] focus:border-[#8EB665] focus:outline-none"
                    >
                      <option value="common">Common</option>
                      <option value="rare">Rare</option>
                      <option value="epic">Epic</option>
                      <option value="legendary">Legendary</option>
                    </select>
                  </div>
                </div>

                <div className="grid grid-cols-2 gap-3">
                  <div>
                    <label className="block text-[11px] font-semibold text-[#9BAE9A]">Gender Target</label>
                    <select
                      value={formData.forGender}
                      onChange={(e) => setFormData({ ...formData, forGender: e.target.value as any })}
                      className="mt-1 w-full rounded-xl border border-[#2E3B32] bg-[#131715] px-3 py-2 text-xs text-[#F0F4E8] focus:border-[#8EB665] focus:outline-none"
                    >
                      <option value="all">Unisex (All)</option>
                      <option value="male">Male Only</option>
                      <option value="female">Female Only</option>
                    </select>
                  </div>
                  <div>
                    <label className="block text-[11px] font-semibold text-[#9BAE9A]">Sparks Cost</label>
                    <input
                      type="number"
                      value={formData.sparksCost}
                      onChange={(e) => setFormData({ ...formData, sparksCost: Number(e.target.value) })}
                      className="mt-1 w-full rounded-xl border border-[#2E3B32] bg-[#131715] px-3 py-2 text-xs text-[#F0F4E8] focus:border-[#8EB665] focus:outline-none"
                      required
                    />
                  </div>
                </div>

                <div className="flex items-center justify-end gap-3 pt-3">
                  <button
                    type="button"
                    onClick={() => setIsAddModalOpen(false)}
                    className="rounded-xl border border-[#2E3B32] px-4 py-2 text-xs font-semibold text-[#9BAE9A] hover:text-[#F0F4E8]"
                  >
                    Cancel
                  </button>
                  <button
                    type="submit"
                    className="rounded-xl bg-[#8EB665] px-4 py-2 text-xs font-bold text-[#131715] hover:bg-[#7ea457]"
                  >
                    Publish Asset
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
