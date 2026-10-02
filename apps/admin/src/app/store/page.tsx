'use client';

import React, { useState, useEffect } from 'react';
import AdminShell from '@/components/AdminShell';
import MetricCard from '@/components/MetricCard';
import { StoreItemDTO } from '@/services/storeService';
import {
  Sparkles,
  Search,
  Plus,
  Shield,
  Palette,
  Award,
  Coffee,
  Shirt,
  Zap,
  Tag,
  Lock,
  Edit,
  Trash2,
  CheckCircle2,
  RefreshCw,
  X,
  TrendingUp,
} from 'lucide-react';

export default function StorePage() {
  const [items, setItems] = useState<StoreItemDTO[]>([]);
  const [loading, setLoading] = useState(true);
  const [search, setSearch] = useState('');
  const [categoryFilter, setCategoryFilter] = useState('All');

  // Modals
  const [selectedItem, setSelectedItem] = useState<StoreItemDTO | null>(null);
  const [isAddModalOpen, setIsAddModalOpen] = useState(false);
  const [isEditModalOpen, setIsEditModalOpen] = useState(false);

  // Form State
  const [formData, setFormData] = useState<{
    title: string;
    subtitle: string;
    category: StoreItemDTO['category'];
    sparksCost: number;
    iconType: string;
    description: string;
    perksText: string;
    isAvailable: boolean;
    isPaywallExclusive: boolean;
  }>({
    title: '',
    subtitle: '',
    category: 'boosters',
    sparksCost: 100,
    iconType: 'bolt',
    description: '',
    perksText: '2x Sparks Multiplier, Stackable with squads',
    isAvailable: true,
    isPaywallExclusive: false,
  });

  const fetchItems = async () => {
    setLoading(true);
    try {
      const params = new URLSearchParams();
      if (search) params.append('search', search);
      if (categoryFilter !== 'All') params.append('category', categoryFilter);

      const res = await fetch(`/api/admin/store?${params.toString()}`);
      const json = await res.json();
      if (json.success) {
        setItems(json.data);
      }
    } catch (err) {
      console.error('Failed to load store items', err);
    } finally {
      setLoading(false);
    }
  };

  useEffect(() => {
    fetchItems();
  }, [categoryFilter]);

  const handleSearchSubmit = (e: React.FormEvent) => {
    e.preventDefault();
    fetchItems();
  };

  const handleCreateItem = async (e: React.FormEvent) => {
    e.preventDefault();
    try {
      const payload = {
        title: formData.title,
        subtitle: formData.subtitle,
        category: formData.category,
        sparksCost: Number(formData.sparksCost),
        iconType: formData.iconType,
        description: formData.description,
        perks: formData.perksText.split(',').map((p) => p.trim()).filter(Boolean),
        isAvailable: formData.isAvailable,
        isPaywallExclusive: formData.isPaywallExclusive,
      };

      const res = await fetch('/api/admin/store', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify(payload),
      });
      const json = await res.json();
      if (json.success) {
        setItems((prev) => [json.data, ...prev]);
        setIsAddModalOpen(false);
      }
    } catch (err) {
      console.error('Error creating store item', err);
    }
  };

  const handleUpdateItem = async (e: React.FormEvent) => {
    e.preventDefault();
    if (!selectedItem) return;
    try {
      const payload = {
        id: selectedItem.id,
        title: formData.title,
        subtitle: formData.subtitle,
        category: formData.category,
        sparksCost: Number(formData.sparksCost),
        iconType: formData.iconType,
        description: formData.description,
        perks: formData.perksText.split(',').map((p) => p.trim()).filter(Boolean),
        isAvailable: formData.isAvailable,
        isPaywallExclusive: formData.isPaywallExclusive,
      };

      const res = await fetch('/api/admin/store', {
        method: 'PUT',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify(payload),
      });
      const json = await res.json();
      if (json.success) {
        setItems((prev) =>
          prev.map((item) => (item.id === selectedItem.id ? json.data : item))
        );
        setIsEditModalOpen(false);
      }
    } catch (err) {
      console.error('Error updating store item', err);
    }
  };

  const handleToggleAvailability = async (id: string) => {
    try {
      const res = await fetch('/api/admin/store', {
        method: 'PATCH',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ id, action: 'toggle_availability' }),
      });
      const json = await res.json();
      if (json.success) {
        setItems((prev) =>
          prev.map((item) => (item.id === id ? { ...item, isAvailable: !item.isAvailable } : item))
        );
      }
    } catch (err) {
      console.error('Error toggling availability', err);
    }
  };

  const handleDeleteItem = async (id: string) => {
    if (!window.confirm('Are you sure you want to remove this perk from the Sparks Store?')) return;
    try {
      const res = await fetch(`/api/admin/store?id=${id}`, {
        method: 'DELETE',
      });
      const json = await res.json();
      if (json.success) {
        setItems((prev) => prev.filter((item) => item.id !== id));
      }
    } catch (err) {
      console.error('Error deleting item', err);
    }
  };

  const totalCatalog = items.length;
  const totalSales = items.reduce((sum, item) => sum + item.salesCount, 0);
  const totalSparksTraded = items.reduce((sum, item) => sum + item.salesCount * item.sparksCost, 0);
  const paywallCount = items.filter((item) => item.isPaywallExclusive).length;

  const renderIcon = (iconType: string) => {
    switch (iconType) {
      case 'shield':
        return <Shield className="h-6 w-6 text-[#34C759]" />;
      case 'elixir':
        return <Zap className="h-6 w-6 text-[#FF9F0A]" />;
      case 'palette':
        return <Palette className="h-6 w-6 text-[#BF5AF2]" />;
      case 'honor':
        return <Award className="h-6 w-6 text-[#FFD60A]" />;
      case 'coffee':
        return <Coffee className="h-6 w-6 text-[#FF453A]" />;
      case 'checkroom':
        return <Shirt className="h-6 w-6 text-[#64D2FF]" />;
      default:
        return <Sparkles className="h-6 w-6 text-[#8EB665]" />;
    }
  };

  return (
    <AdminShell>
      <div className="space-y-6">
        {/* Header */}
        <div className="flex flex-col gap-4 sm:flex-row sm:items-center sm:justify-between">
          <div>
            <h1 className="font-bubble text-2xl font-bold tracking-tight text-[#F0F4E8] sm:text-3xl">
              Sparks Economy & Store Manager
            </h1>
            <p className="text-xs text-[#9BAE9A]">
              Configure student inventory perks, pricing tiers, streak shields, and monetization drops.
            </p>
          </div>
          <div className="flex items-center gap-3">
            <button
              onClick={() => fetchItems()}
              className="flex items-center gap-2 rounded-xl border border-[#2E3B32] bg-[#1B231D] px-3.5 py-2 text-xs font-semibold text-[#9BAE9A] hover:text-[#F0F4E8]"
            >
              <RefreshCw className={`h-3.5 w-3.5 ${loading ? 'animate-spin' : ''}`} />
              <span>Refresh</span>
            </button>
            <button
              onClick={() => {
                setFormData({
                  title: '',
                  subtitle: '',
                  category: 'boosters',
                  sparksCost: 100,
                  iconType: 'bolt',
                  description: '',
                  perksText: '2x Sparks Multiplier, Stackable with squads',
                  isAvailable: true,
                  isPaywallExclusive: false,
                });
                setIsAddModalOpen(true);
              }}
              className="flex items-center gap-2 rounded-xl bg-[#8EB665] px-4 py-2 text-xs font-bold text-[#131715] shadow-md shadow-[#8EB665]/20 hover:bg-[#7ea457]"
            >
              <Plus className="h-4 w-4" />
              <span>New Store Item</span>
            </button>
          </div>
        </div>

        {/* KPIs */}
        <div className="grid grid-cols-1 gap-4 sm:grid-cols-2 lg:grid-cols-4">
          <MetricCard
            title="Catalog Items"
            value={totalCatalog.toString()}
            subtitle="Active in-app store products"
            icon={Tag}
            badge="Live Catalog"
            badgeType="neutral"
          />
          <MetricCard
            title="Total Redemptions"
            value={totalSales.toLocaleString()}
            subtitle="Completed student transactions"
            icon={TrendingUp}
            badge="+31% this sprint"
            badgeType="positive"
          />
          <MetricCard
            title="Sparks Transacted"
            value={totalSparksTraded.toLocaleString()}
            subtitle="Tokens redeemed by scholars"
            icon={Sparkles}
            badge="High Velocity"
            badgeType="positive"
          />
          <MetricCard
            title="Exclusive Paywalls"
            value={paywallCount.toString()}
            subtitle="Premium tier perks locked"
            icon={Lock}
            badge="VIP Catalog"
            badgeType="neutral"
          />
        </div>

        {/* Search & Category Filter */}
        <div className="rounded-2xl border border-[#2E3B32] bg-[#1B231D] p-4 shadow-sm">
          <div className="flex flex-col gap-3 lg:flex-row lg:items-center lg:justify-between">
            <form onSubmit={handleSearchSubmit} className="relative flex-1">
              <Search className="absolute left-3.5 top-1/2 h-4 w-4 -translate-y-1/2 text-[#9BAE9A]" />
              <input
                type="text"
                placeholder="Search items by title, perks, or description..."
                value={search}
                onChange={(e) => setSearch(e.target.value)}
                className="w-full rounded-xl border border-[#2E3B32] bg-[#131715] py-2.5 pl-10 pr-4 text-xs text-[#F0F4E8] placeholder-[#9BAE9A]/60 focus:border-[#8EB665] focus:outline-none"
              />
            </form>

            <div className="flex items-center gap-2">
              <span className="text-[11px] font-semibold text-[#9BAE9A]">Category:</span>
              <select
                value={categoryFilter}
                onChange={(e) => setCategoryFilter(e.target.value)}
                className="rounded-xl border border-[#2E3B32] bg-[#131715] px-3 py-2 text-xs text-[#F0F4E8] focus:border-[#8EB665] focus:outline-none"
              >
                <option value="All">All Categories</option>
                <option value="boosters">Boosters & Shields</option>
                <option value="themes">Color Themes</option>
                <option value="badges">Merit Badges</option>
                <option value="perks">Campus Vouchers</option>
                <option value="avatar">Avatar Apparel</option>
              </select>
            </div>
          </div>
        </div>

        {/* Store Items Bento Grid */}
        <div className="grid grid-cols-1 gap-5 md:grid-cols-2 lg:grid-cols-3">
          {items.map((item) => (
            <div
              key={item.id}
              className={`flex flex-col justify-between rounded-2xl border bg-[#1B231D] p-5 shadow-sm transition-all ${
                item.isAvailable ? 'border-[#2E3B32] hover:border-[#8EB665]/60' : 'border-[#FF453A]/30 opacity-70'
              }`}
            >
              <div>
                {/* Top Row */}
                <div className="flex items-start justify-between">
                  <div className="flex items-center gap-3">
                    <div className="flex h-12 w-12 items-center justify-center rounded-2xl border border-[#2E3B32] bg-[#131715]">
                      {renderIcon(item.iconType)}
                    </div>
                    <div>
                      <div className="flex items-center gap-2">
                        <h3 className="font-bubble text-base font-bold text-[#F0F4E8]">{item.title}</h3>
                        {item.isPaywallExclusive && (
                          <span className="flex items-center gap-1 rounded-full bg-[#FFD60A]/15 px-2 py-0.5 text-[9.5px] font-bold text-[#FFD60A]">
                            <Lock className="h-2.5 w-2.5" />
                            EXCLUSIVE
                          </span>
                        )}
                      </div>
                      <p className="text-xs text-[#8EB665] font-medium">{item.subtitle}</p>
                    </div>
                  </div>

                  <div className="flex items-center gap-1">
                    <button
                      onClick={() => {
                        setSelectedItem(item);
                        setFormData({
                          title: item.title,
                          subtitle: item.subtitle,
                          category: item.category,
                          sparksCost: item.sparksCost,
                          iconType: item.iconType,
                          description: item.description,
                          perksText: item.perks.join(', '),
                          isAvailable: item.isAvailable,
                          isPaywallExclusive: item.isPaywallExclusive,
                        });
                        setIsEditModalOpen(true);
                      }}
                      className="rounded-lg border border-[#2E3B32] p-1.5 text-[#9BAE9A] hover:border-[#8EB665] hover:text-[#8EB665]"
                      title="Edit Item"
                    >
                      <Edit className="h-3.5 w-3.5" />
                    </button>
                    <button
                      onClick={() => handleDeleteItem(item.id)}
                      className="rounded-lg border border-[#2E3B32] p-1.5 text-[#FF453A] hover:border-[#FF453A] hover:bg-[#FF453A]/10"
                      title="Delete Item"
                    >
                      <Trash2 className="h-3.5 w-3.5" />
                    </button>
                  </div>
                </div>

                {/* Description */}
                <p className="mt-3 text-xs text-[#9BAE9A] line-clamp-2">{item.description}</p>

                {/* Perks Checklist */}
                <div className="mt-3 space-y-1.5 border-t border-[#2E3B32]/60 pt-3">
                  {item.perks.map((perk, idx) => (
                    <div key={idx} className="flex items-center gap-2 text-[11px] text-[#F0F4E8]">
                      <div className="h-1.5 w-1.5 rounded-full bg-[#8EB665]" />
                      <span>{perk}</span>
                    </div>
                  ))}
                </div>
              </div>

              {/* Bottom Details */}
              <div className="mt-5 border-t border-[#2E3B32]/60 pt-3">
                <div className="flex items-center justify-between">
                  <div className="flex items-center gap-1.5">
                    <Sparkles className="h-4 w-4 text-[#FFD60A]" />
                    <span className="font-bubble text-base font-bold text-[#F0F4E8]">
                      {item.sparksCost} <span className="text-[11px] font-normal text-[#9BAE9A]">Sparks</span>
                    </span>
                  </div>

                  <div className="flex items-center gap-3">
                    <span className="text-[11px] text-[#9BAE9A]">{item.salesCount} sold</span>
                    <button
                      onClick={() => handleToggleAvailability(item.id)}
                      className={`rounded-full px-2.5 py-0.5 text-[10px] font-bold uppercase transition-all ${
                        item.isAvailable
                          ? 'bg-[#34C759]/15 text-[#34C759] hover:bg-[#34C759]/25'
                          : 'bg-[#FF453A]/15 text-[#FF453A] hover:bg-[#FF453A]/25'
                      }`}
                    >
                      {item.isAvailable ? 'Active' : 'Archived'}
                    </button>
                  </div>
                </div>
              </div>
            </div>
          ))}
        </div>

        {/* Add / Edit Store Item Modal */}
        {(isAddModalOpen || isEditModalOpen) && (
          <div className="fixed inset-0 z-50 flex items-center justify-center bg-black/60 backdrop-blur-sm p-4">
            <div className="w-full max-w-md rounded-2xl border border-[#2E3B32] bg-[#1B231D] p-6 shadow-2xl">
              <div className="flex items-center justify-between border-b border-[#2E3B32] pb-4">
                <h3 className="font-bubble text-base font-bold text-[#F0F4E8]">
                  {isAddModalOpen ? 'Create In-App Store Perk' : 'Edit Store Item'}
                </h3>
                <button
                  onClick={() => {
                    setIsAddModalOpen(false);
                    setIsEditModalOpen(false);
                  }}
                  className="rounded-lg border border-[#2E3B32] p-1 text-[#9BAE9A] hover:text-[#F0F4E8]"
                >
                  <X className="h-4 w-4" />
                </button>
              </div>

              <form onSubmit={isAddModalOpen ? handleCreateItem : handleUpdateItem} className="mt-4 space-y-3.5">
                <div>
                  <label className="block text-[11px] font-semibold text-[#9BAE9A]">Perk Title</label>
                  <input
                    type="text"
                    value={formData.title}
                    onChange={(e) => setFormData({ ...formData, title: e.target.value })}
                    className="mt-1 w-full rounded-xl border border-[#2E3B32] bg-[#131715] px-3 py-2 text-xs text-[#F0F4E8] focus:border-[#8EB665] focus:outline-none"
                    placeholder="e.g. 7-Day Streak Insurance"
                    required
                  />
                </div>

                <div>
                  <label className="block text-[11px] font-semibold text-[#9BAE9A]">Subtitle / Badge Label</label>
                  <input
                    type="text"
                    value={formData.subtitle}
                    onChange={(e) => setFormData({ ...formData, subtitle: e.target.value })}
                    className="mt-1 w-full rounded-xl border border-[#2E3B32] bg-[#131715] px-3 py-2 text-xs text-[#F0F4E8] focus:border-[#8EB665] focus:outline-none"
                    placeholder="e.g. Automatic Midnight Fallback"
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
                      <option value="boosters">Boosters & Shields</option>
                      <option value="themes">Color Themes</option>
                      <option value="badges">Merit Badges</option>
                      <option value="perks">Campus Vouchers</option>
                      <option value="avatar">Avatar Apparel</option>
                    </select>
                  </div>
                  <div>
                    <label className="block text-[11px] font-semibold text-[#9BAE9A]">Icon Preset</label>
                    <select
                      value={formData.iconType}
                      onChange={(e) => setFormData({ ...formData, iconType: e.target.value })}
                      className="mt-1 w-full rounded-xl border border-[#2E3B32] bg-[#131715] px-3 py-2 text-xs text-[#F0F4E8] focus:border-[#8EB665] focus:outline-none"
                    >
                      <option value="shield">Shield</option>
                      <option value="elixir">Elixir (Zap)</option>
                      <option value="palette">Palette</option>
                      <option value="honor">Honor Crest</option>
                      <option value="coffee">Coffee Cup</option>
                      <option value="checkroom">Outfit / Checkroom</option>
                      <option value="bolt">Bolt</option>
                    </select>
                  </div>
                </div>

                <div>
                  <label className="block text-[11px] font-semibold text-[#9BAE9A]">Sparks Price</label>
                  <input
                    type="number"
                    value={formData.sparksCost}
                    onChange={(e) => setFormData({ ...formData, sparksCost: Number(e.target.value) })}
                    className="mt-1 w-full rounded-xl border border-[#2E3B32] bg-[#131715] px-3 py-2 text-xs text-[#F0F4E8] focus:border-[#8EB665] focus:outline-none"
                    required
                  />
                </div>

                <div>
                  <label className="block text-[11px] font-semibold text-[#9BAE9A]">Item Description</label>
                  <textarea
                    rows={2}
                    value={formData.description}
                    onChange={(e) => setFormData({ ...formData, description: e.target.value })}
                    className="mt-1 w-full rounded-xl border border-[#2E3B32] bg-[#131715] px-3 py-2 text-xs text-[#F0F4E8] focus:border-[#8EB665] focus:outline-none"
                    required
                  />
                </div>

                <div>
                  <label className="block text-[11px] font-semibold text-[#9BAE9A]">Perks (Comma separated)</label>
                  <input
                    type="text"
                    value={formData.perksText}
                    onChange={(e) => setFormData({ ...formData, perksText: e.target.value })}
                    className="mt-1 w-full rounded-xl border border-[#2E3B32] bg-[#131715] px-3 py-2 text-xs text-[#F0F4E8] focus:border-[#8EB665] focus:outline-none"
                    required
                  />
                </div>

                <div className="flex items-center gap-4 pt-1">
                  <label className="flex items-center gap-2 text-xs text-[#F0F4E8] cursor-pointer">
                    <input
                      type="checkbox"
                      checked={formData.isPaywallExclusive}
                      onChange={(e) => setFormData({ ...formData, isPaywallExclusive: e.target.checked })}
                      className="rounded border-[#2E3B32] bg-[#131715] text-[#8EB665] focus:ring-[#8EB665]"
                    />
                    <span>Paywall / Exclusive Drop</span>
                  </label>
                </div>

                <div className="flex items-center justify-end gap-3 pt-3">
                  <button
                    type="button"
                    onClick={() => {
                      setIsAddModalOpen(false);
                      setIsEditModalOpen(false);
                    }}
                    className="rounded-xl border border-[#2E3B32] px-4 py-2 text-xs font-semibold text-[#9BAE9A] hover:text-[#F0F4E8]"
                  >
                    Cancel
                  </button>
                  <button
                    type="submit"
                    className="rounded-xl bg-[#8EB665] px-4 py-2 text-xs font-bold text-[#131715] hover:bg-[#7ea457]"
                  >
                    {isAddModalOpen ? 'Publish Perk' : 'Update Item'}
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
