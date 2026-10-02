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
  X,
  Crown,
  CheckCircle2,
  Lock,
} from 'lucide-react';

export default function AvatarStudioPage() {
  const [assets, setAssets] = useState<AvatarAssetDTO[]>([]);
  const [loading, setLoading] = useState(true);
  const [search, setSearch] = useState('');
  const [categoryFilter, setCategoryFilter] = useState('All');

  // Interactive Live Vector Avatar Canvas State
  const [previewGender, setPreviewGender] = useState<'male' | 'female'>('male');
  const [previewSkin, setPreviewSkin] = useState('#F0C49F');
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
      }
    } catch (err) {
      console.error('Error creating avatar asset', err);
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
      title="Avatar Character Studio & Asset Drops"
      subtitle="Modular Vector Character Customizer, Skin & Style Tiers & Store Drops"
      onRefresh={fetchAssets}
      isRefreshing={loading}
    >
      <div className="space-y-8">
        {/* KPI Strip */}
        <div className="grid grid-cols-1 gap-5 sm:grid-cols-3">
          <MetricCard
            title="Character Assets"
            value={assets.length.toString()}
            subtitle="Vector Layers"
            isImportant={true}
            icon={Palette}
            iconColor="#5B8A3C"
          />
          <MetricCard
            title="Premium Drops"
            value={assets.filter((a) => a.rarity === 'legendary' || a.rarity === 'epic').length.toString()}
            subtitle="Epic & Legendary"
            icon={Crown}
            iconColor="#FF9500"
          />
          <MetricCard
            title="Active Customizer"
            value="Zain Ul Abedin"
            subtitle="Student Fitted"
            icon={Sparkles}
            iconColor="#5856D6"
          />
        </div>

        {/* Live Vector Character Preview & Fitting Room (Thick Border) */}
        <div className="grid grid-cols-1 lg:grid-cols-3 gap-6">
          {/* Left Canvas Preview (1 col) */}
          <div className="rounded-3xl border-2 border-[#5B8A3C] dark:border-[#8EB665] bg-white dark:bg-[#1B231D] p-6 shadow-sm flex flex-col items-center justify-between">
            <div className="w-full flex items-center justify-between border-b border-[#E2E8DF] dark:border-[#2E3B32] pb-3">
              <h3 className="text-sm font-bold text-[#151C16] dark:text-[#F0F4E8]">
                Live Vector Preview Canvas
              </h3>
              <span className="rounded-full bg-[#E8F2D8] dark:bg-[#222B25] px-2.5 py-0.5 text-[10.5px] font-bold text-[#5B8A3C] dark:text-[#8EB665] border border-[#5B8A3C]/30">
                Duolingo / Apple Style
              </span>
            </div>

            {/* Scalable Vector Avatar Rendering */}
            <div className="my-6 relative flex h-48 w-48 items-center justify-center rounded-3xl bg-[#F6F8F5] dark:bg-[#222B25] border-2 border-[#5B8A3C] shadow-inner overflow-hidden">
              <svg viewBox="0 0 160 160" className="w-40 h-40">
                {/* Background Disc */}
                <circle cx="80" cy="80" r="75" fill="#E8F2D8" />
                
                {/* Body / Outfit */}
                <path
                  d="M 40 145 C 40 115, 120 115, 120 145 Z"
                  fill="#5B8A3C"
                  stroke="#151C16"
                  strokeWidth="3"
                />
                
                {/* Collar */}
                <path d="M 65 125 L 80 140 L 95 125" fill="#FAFAFC" stroke="#151C16" strokeWidth="2.5" />

                {/* Head / Skin */}
                <circle cx="80" cy="75" r="38" fill={previewSkin} stroke="#151C16" strokeWidth="3" />

                {/* Cheeks */}
                <circle cx="58" cy="84" r="5" fill="#FF8585" opacity="0.4" />
                <circle cx="102" cy="84" r="5" fill="#FF8585" opacity="0.4" />

                {/* Eyes */}
                <ellipse cx="66" cy="74" rx="4" ry="6" fill="#151C16" />
                <ellipse cx="94" cy="74" rx="4" ry="6" fill="#151C16" />
                <circle cx="67" cy="72" r="1.5" fill="#FFFFFF" />
                <circle cx="95" cy="72" r="1.5" fill="#FFFFFF" />

                {/* Eyebrows */}
                <path d="M 60 64 Q 67 60 73 64" stroke="#151C16" strokeWidth="2.5" strokeLinecap="round" fill="none" />
                <path d="M 87 64 Q 93 60 100 64" stroke="#151C16" strokeWidth="2.5" strokeLinecap="round" fill="none" />

                {/* Smile */}
                <path d="M 72 88 Q 80 96 88 88" stroke="#151C16" strokeWidth="2.5" strokeLinecap="round" fill="none" />

                {/* Glasses (if equipped) */}
                {previewGlasses !== 'none' && (
                  <g stroke="#151C16" strokeWidth="3" fill="none">
                    <circle cx="66" cy="74" r="11" />
                    <circle cx="94" cy="74" r="11" />
                    <line x1="77" y1="74" x2="83" y2="74" />
                  </g>
                )}

                {/* Facial Hair (if male) */}
                {previewGender === 'male' && previewFacialHair !== 'none' && (
                  <path
                    d="M 60 88 Q 80 114 100 88 Q 80 102 60 88 Z"
                    fill={previewHairColor}
                    stroke="#151C16"
                    strokeWidth="2"
                  />
                )}

                {/* Hair */}
                <path
                  d="M 44 65 C 44 32, 116 32, 116 65 C 116 50, 100 42, 80 42 C 60 42, 44 50, 44 65 Z"
                  fill={previewHairColor}
                  stroke="#151C16"
                  strokeWidth="3"
                />
              </svg>
            </div>

            <div className="w-full text-center">
              <p className="text-xs font-bold text-[#151C16] dark:text-[#F0F4E8]">
                Student Scholar: Zain Ul Abedin
              </p>
              <p className="text-[11px] text-[#5F7362] dark:text-[#9BAE9A]">
                PTUT · Software Engineering Technology
              </p>
            </div>
          </div>

          {/* Right Fitting Controls (2 cols) */}
          <div className="rounded-3xl border border-[#E2E8DF] dark:border-[#2E3B32] bg-white dark:bg-[#1B231D] p-6 shadow-sm lg:col-span-2 flex flex-col justify-between">
            <div>
              <div className="flex items-center justify-between border-b border-[#E2E8DF] dark:border-[#2E3B32] pb-4">
                <div>
                  <h3 className="text-base font-bold text-[#151C16] dark:text-[#F0F4E8]">
                    Fitting Room Controls
                  </h3>
                  <p className="text-xs text-[#5F7362] dark:text-[#9BAE9A]">
                    Live real-time avatar layer rendering for student profiles
                  </p>
                </div>

                {/* Gender Toggle */}
                <div className="flex items-center rounded-xl border border-[#E2E8DF] dark:border-[#2E3B32] bg-[#F6F8F5] dark:bg-[#222B25] p-1 text-xs font-semibold">
                  <button
                    onClick={() => setPreviewGender('male')}
                    className={`rounded-lg px-3 py-1 transition-all ${
                      previewGender === 'male'
                        ? 'bg-[#5B8A3C] text-white shadow-xs font-bold'
                        : 'text-[#5F7362] dark:text-[#9BAE9A]'
                    }`}
                  >
                    Male
                  </button>
                  <button
                    onClick={() => setPreviewGender('female')}
                    className={`rounded-lg px-3 py-1 transition-all ${
                      previewGender === 'female'
                        ? 'bg-[#5B8A3C] text-white shadow-xs font-bold'
                        : 'text-[#5F7362] dark:text-[#9BAE9A]'
                    }`}
                  >
                    Female
                  </button>
                </div>
              </div>

              {/* Swatch Pickers */}
              <div className="mt-5 space-y-4 text-xs">
                {/* Skin Tones */}
                <div>
                  <label className="font-semibold text-[#5F7362] dark:text-[#9BAE9A]">
                    Skin Tone Complexion
                  </label>
                  <div className="mt-2 flex items-center gap-2">
                    {['#FDE2D0', '#F0C49F', '#D39D73', '#9D6740', '#633D22'].map((tone) => (
                      <button
                        key={tone}
                        onClick={() => setPreviewSkin(tone)}
                        className={`h-8 w-8 rounded-full border-2 transition-transform ${
                          previewSkin === tone
                            ? 'border-[#5B8A3C] scale-110 shadow-sm'
                            : 'border-transparent hover:scale-105'
                        }`}
                        style={{ backgroundColor: tone }}
                      />
                    ))}
                  </div>
                </div>

                {/* Hair Colors */}
                <div>
                  <label className="font-semibold text-[#5F7362] dark:text-[#9BAE9A]">
                    Hair & Beard Dye
                  </label>
                  <div className="mt-2 flex items-center gap-2">
                    {['#2C1D11', '#4A3728', '#8B5A2B', '#E5A65D', '#5B8A3C', '#222B25'].map((color) => (
                      <button
                        key={color}
                        onClick={() => setPreviewHairColor(color)}
                        className={`h-8 w-8 rounded-full border-2 transition-transform ${
                          previewHairColor === color
                            ? 'border-[#5B8A3C] scale-110 shadow-sm'
                            : 'border-transparent hover:scale-105'
                        }`}
                        style={{ backgroundColor: color }}
                      />
                    ))}
                  </div>
                </div>

                {/* Glasses & Accessories */}
                <div className="grid grid-cols-2 gap-3 pt-2">
                  <div>
                    <label className="font-semibold text-[#5F7362] dark:text-[#9BAE9A]">
                      Spectacles / Eyewear
                    </label>
                    <select
                      value={previewGlasses}
                      onChange={(e) => setPreviewGlasses(e.target.value)}
                      className="mt-1.5 w-full rounded-xl border border-[#E2E8DF] dark:border-[#2E3B32] bg-[#F6F8F5] dark:bg-[#222B25] p-2.5 text-xs text-[#151C16] dark:text-[#F0F4E8] outline-none focus:border-[#5B8A3C]"
                    >
                      <option value="glasses_round_retro">Round Retro Glasses</option>
                      <option value="glasses_architect">Architect Wireframes</option>
                      <option value="none">No Spectacles</option>
                    </select>
                  </div>

                  <div>
                    <label className="font-semibold text-[#5F7362] dark:text-[#9BAE9A]">
                      Facial Hair (Male Only)
                    </label>
                    <select
                      disabled={previewGender === 'female'}
                      value={previewFacialHair}
                      onChange={(e) => setPreviewFacialHair(e.target.value)}
                      className="mt-1.5 w-full rounded-xl border border-[#E2E8DF] dark:border-[#2E3B32] bg-[#F6F8F5] dark:bg-[#222B25] p-2.5 text-xs text-[#151C16] dark:text-[#F0F4E8] outline-none focus:border-[#5B8A3C] disabled:opacity-50"
                    >
                      <option value="short_beard">Trimmed Executive Beard</option>
                      <option value="mustache_classic">Classic Mustache</option>
                      <option value="none">Clean Shaven</option>
                    </select>
                  </div>
                </div>
              </div>
            </div>

            <div className="mt-6 flex items-center justify-between border-t border-[#E2E8DF] dark:border-[#2E3B32] pt-4">
              <span className="text-xs text-[#5F7362] dark:text-[#9BAE9A]">
                Rendering at 60 FPS Canvas Vector Layering
              </span>
              <button
                onClick={() => setIsAddModalOpen(true)}
                className="flex items-center gap-2 rounded-xl bg-[#5B8A3C] px-4 py-2 text-xs font-bold text-white hover:bg-[#4d7532] transition-colors shadow-sm"
              >
                <Plus className="h-4 w-4" />
                <span>Publish New Asset Drop</span>
              </button>
            </div>
          </div>
        </div>

        {/* Asset Catalog Grid */}
        <div className="space-y-4">
          <div className="flex flex-col sm:flex-row items-stretch sm:items-center justify-between gap-4 rounded-2xl border border-[#E2E8DF] dark:border-[#2E3B32] bg-white dark:bg-[#1B231D] p-4 shadow-sm">
            <div className="relative flex-1">
              <Search className="absolute left-3.5 top-1/2 h-4 w-4 -translate-y-1/2 text-[#5F7362] dark:text-[#9BAE9A]" />
              <input
                type="text"
                value={search}
                onChange={(e) => setSearch(e.target.value)}
                placeholder="Search avatar asset by title or keyword..."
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
              <option value="glasses">Glasses</option>
              <option value="expression">Expressions</option>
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
                    <span className="text-[11px] font-bold uppercase tracking-wider text-[#5B8A3C] dark:text-[#8EB665]">
                      {asset.category}
                    </span>
                    <button
                      onClick={() => handleDeleteAsset(asset.id)}
                      className="rounded-lg p-1 text-[#5F7362] dark:text-[#9BAE9A] hover:text-[#FF453A]"
                    >
                      <Trash2 className="h-3.5 w-3.5" />
                    </button>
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

        {/* Modal: Add Asset Drop */}
        {isAddModalOpen && (
          <div className="fixed inset-0 z-50 flex items-center justify-center bg-black/50 p-4 backdrop-blur-xs">
            <div className="w-full max-w-md rounded-3xl border border-[#E2E8DF] dark:border-[#2E3B32] bg-white dark:bg-[#1B231D] p-6 shadow-xl">
              <div className="flex items-center justify-between border-b border-[#E2E8DF] dark:border-[#2E3B32] pb-3">
                <h3 className="text-base font-bold text-[#151C16] dark:text-[#F0F4E8]">
                  Publish Avatar Asset Drop
                </h3>
                <button
                  onClick={() => setIsAddModalOpen(false)}
                  className="rounded-lg p-1 text-[#5F7362] dark:text-[#9BAE9A]"
                >
                  <X className="h-4 w-4" />
                </button>
              </div>

              <form onSubmit={handleCreateAsset} className="mt-4 space-y-4 text-xs">
                <div>
                  <label className="font-semibold text-[#5F7362] dark:text-[#9BAE9A]">Asset Name</label>
                  <input
                    type="text"
                    required
                    placeholder="e.g. Vintage Leather Aviator"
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
                      <option value="expression">Expression</option>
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

                <div className="flex items-center justify-end gap-3 border-t border-[#E2E8DF] dark:border-[#2E3B32] pt-4">
                  <button
                    type="button"
                    onClick={() => setIsAddModalOpen(false)}
                    className="rounded-xl border border-[#E2E8DF] dark:border-[#2E3B32] px-4 py-2 text-xs font-semibold text-[#5F7362] dark:text-[#9BAE9A]"
                  >
                    Cancel
                  </button>
                  <button
                    type="submit"
                    className="rounded-xl bg-[#5B8A3C] px-5 py-2 text-xs font-bold text-white hover:bg-[#4d7532] transition-colors shadow-sm"
                  >
                    Publish Drop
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
