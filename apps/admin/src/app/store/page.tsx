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
  Edit,
  Trash2,
  CheckCircle2,
  X,
  Lock,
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
    perksText: '2x Sparks Multiplier',
    isAvailable: true,
    isPaywallExclusive: false,
  });

  const fetchItems = async () => {
    setLoading(true);
    try {
      const res = await fetch('/api/admin/store');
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
  }, []);

  const handleSaveItem = async (e: React.FormEvent) => {
    e.preventDefault();
    const perks = formData.perksText
      .split(',')
      .map((p) => p.trim())
      .filter(Boolean);

    const payload = {
      ...formData,
      perks,
    };

    try {
      if (isEditModalOpen && selectedItem) {
        const res = await fetch('/api/admin/store', {
          method: 'PUT',
          headers: { 'Content-Type': 'application/json' },
          body: JSON.stringify({ id: selectedItem.id, ...payload }),
        });
        const json = await res.json();
        if (json.success) {
          setItems((prev) =>
            prev.map((i) => (i.id === selectedItem.id ? json.data : i))
          );
          setIsEditModalOpen(false);
        }
      } else {
        const res = await fetch('/api/admin/store', {
          method: 'POST',
          headers: { 'Content-Type': 'application/json' },
          body: JSON.stringify(payload),
        });
        const json = await res.json();
        if (json.success) {
          setItems((prev) => [...prev, json.data]);
          setIsAddModalOpen(false);
        }
      }
    } catch (err) {
      console.error('Error saving store item', err);
    }
  };

  const handleDeleteItem = async (id: string) => {
    if (!confirm('Remove this store product from the catalog?')) return;
    try {
      const res = await fetch(`/api/admin/store?id=${id}`, { method: 'DELETE' });
      const json = await res.json();
      if (json.success) {
        setItems((prev) => prev.filter((i) => i.id !== id));
      }
    } catch (err) {
      console.error('Error deleting store item', err);
    }
  };

  const getCategoryIcon = (category: string) => {
    switch (category) {
      case 'boosters':
        return <Shield className="h-4 w-4 text-[#34C759]" />;
      case 'themes':
        return <Palette className="h-4 w-4 text-[#5856D6]" />;
      case 'crests':
        return <Award className="h-4 w-4 text-[#FF9500]" />;
      case 'vouchers':
        return <Coffee className="h-4 w-4 text-[#32ADE6]" />;
      default:
        return <Shirt className="h-4 w-4 text-[#5B8A3C] dark:text-[#8EB665]" />;
    }
  };

  const filteredItems = items.filter((item) => {
    const matchesSearch =
      item.title.toLowerCase().includes(search.toLowerCase()) ||
      item.description.toLowerCase().includes(search.toLowerCase());
    const matchesCat = categoryFilter === 'All' || item.category === categoryFilter;
    return matchesSearch && matchesCat;
  });

  return (
    <AdminShell
      title="Store Catalog & Sparks Monetization"
      subtitle="Digital Catalog Management, Sparks Pricing Modifiers & Pro VIP Perks"
      onRefresh={fetchItems}
      isRefreshing={loading}
    >
      <div className="space-y-8">
        {/* KPI Strip */}
        <div className="grid grid-cols-1 gap-5 sm:grid-cols-3">
          <MetricCard
            title="Catalog Items"
            value={items.length.toString()}
            subtitle="Active Products"
            isImportant={true}
            icon={Sparkles}
            iconColor="#5856D6"
          />
          <MetricCard
            title="Avg Item Price"
            value="350 Sparks"
            subtitle="Catalog Economy"
            icon={Zap}
            iconColor="#FF9500"
          />
          <MetricCard
            title="Pro Exclusive Drops"
            value={items.filter((i) => i.isPaywallExclusive).length.toString()}
            subtitle="VIP Perks"
            icon={Lock}
            iconColor="#5B8A3C"
          />
        </div>

        {/* Action Controls */}
        <div className="flex flex-col sm:flex-row items-stretch sm:items-center justify-between gap-4 rounded-2xl border border-[#E2E8DF] dark:border-[#2E3B32] bg-white dark:bg-[#1B231D] p-4 shadow-sm">
          <div className="relative flex-1">
            <Search className="absolute left-3.5 top-1/2 h-4 w-4 -translate-y-1/2 text-[#5F7362] dark:text-[#9BAE9A]" />
            <input
              type="text"
              value={search}
              onChange={(e) => setSearch(e.target.value)}
              placeholder="Search store catalog by item title or description..."
              className="w-full rounded-xl border border-[#E2E8DF] dark:border-[#2E3B32] bg-[#F6F8F5] dark:bg-[#222B25] pl-10 pr-4 py-2.5 text-xs text-[#151C16] dark:text-[#F0F4E8] placeholder-[#5F7362]/60 dark:placeholder-[#9BAE9A]/60 outline-none transition-all focus:border-[#5B8A3C]"
            />
          </div>

          <div className="flex items-center gap-3">
            <select
              value={categoryFilter}
              onChange={(e) => setCategoryFilter(e.target.value)}
              className="h-10 rounded-xl border border-[#E2E8DF] dark:border-[#2E3B32] bg-[#F6F8F5] dark:bg-[#222B25] px-3 text-xs font-semibold text-[#151C16] dark:text-[#F0F4E8] outline-none focus:border-[#5B8A3C]"
            >
              <option value="All">All Categories</option>
              <option value="boosters">Boosters</option>
              <option value="apparel">Apparel</option>
              <option value="themes">Themes</option>
              <option value="crests">Crests</option>
              <option value="vouchers">Vouchers</option>
            </select>

            <button
              onClick={() => {
                setFormData({
                  title: '',
                  subtitle: '',
                  category: 'boosters',
                  sparksCost: 100,
                  iconType: 'bolt',
                  description: '',
                  perksText: '2x Sparks Multiplier',
                  isAvailable: true,
                  isPaywallExclusive: false,
                });
                setIsAddModalOpen(true);
              }}
              className="flex h-10 items-center gap-2 rounded-xl bg-[#5B8A3C] px-4 text-xs font-bold text-white hover:bg-[#4d7532] transition-colors shadow-sm"
            >
              <Plus className="h-4 w-4" />
              <span>Add Store Product</span>
            </button>
          </div>
        </div>

        {/* Catalog Grid */}
        <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-5">
          {filteredItems.map((item) => (
            <div
              key={item.id}
              className={`rounded-3xl bg-white dark:bg-[#1B231D] p-5 shadow-sm flex flex-col justify-between transition-all ${
                item.isPaywallExclusive
                  ? 'border-2 border-[#5856D6]'
                  : 'border border-[#E2E8DF] dark:border-[#2E3B32] hover:border-[#5B8A3C]'
              }`}
            >
              <div>
                <div className="flex items-start justify-between border-b border-[#E2E8DF] dark:border-[#2E3B32] pb-3">
                  <div className="flex items-center gap-2.5">
                    <div className="flex h-10 w-10 items-center justify-center rounded-xl bg-[#F6F8F5] dark:bg-[#222B25] border border-[#E2E8DF] dark:border-[#2E3B32]">
                      {getCategoryIcon(item.category)}
                    </div>
                    <div>
                      <h3 className="text-sm font-bold text-[#151C16] dark:text-[#F0F4E8]">
                        {item.title}
                      </h3>
                      <p className="text-[11px] text-[#5F7362] dark:text-[#9BAE9A] capitalize">
                        {item.category}
                      </p>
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
                      className="rounded-lg border border-[#E2E8DF] dark:border-[#2E3B32] p-1.5 text-[#5F7362] dark:text-[#9BAE9A] hover:border-[#5B8A3C] hover:text-[#5B8A3C] transition-colors"
                      title="Edit Item"
                    >
                      <Edit className="h-3.5 w-3.5" />
                    </button>
                    <button
                      onClick={() => handleDeleteItem(item.id)}
                      className="rounded-lg border border-[#E2E8DF] dark:border-[#2E3B32] p-1.5 text-[#5F7362] dark:text-[#9BAE9A] hover:border-[#FF453A] hover:text-[#FF453A] transition-colors"
                      title="Delete Item"
                    >
                      <Trash2 className="h-3.5 w-3.5" />
                    </button>
                  </div>
                </div>

                <p className="mt-3 text-xs text-[#5F7362] dark:text-[#9BAE9A] line-clamp-2">
                  {item.description}
                </p>

                {/* Perks list */}
                <div className="mt-3 flex flex-wrap gap-1">
                  {item.perks.map((perk) => (
                    <span
                      key={perk}
                      className="rounded-md bg-[#F6F8F5] dark:bg-[#222B25] px-2 py-0.5 text-[10.5px] font-semibold text-[#151C16] dark:text-[#F0F4E8] border border-[#E2E8DF] dark:border-[#2E3B32]"
                    >
                      {perk}
                    </span>
                  ))}
                </div>
              </div>

              {/* Footer Price & Availability */}
              <div className="mt-5 border-t border-[#E2E8DF] dark:border-[#2E3B32] pt-3 flex items-center justify-between">
                <span className="inline-flex items-center gap-1 font-bold text-sm text-[#FF9500]">
                  <Sparkles className="h-4 w-4" />
                  <span>{item.sparksCost} Sparks</span>
                </span>

                <div className="flex items-center gap-1.5">
                  {item.isPaywallExclusive && (
                    <span className="rounded-full bg-[#5856D6]/10 px-2 py-0.5 text-[10.5px] font-bold text-[#5856D6] border border-[#5856D6]/30">
                      VIP Pro
                    </span>
                  )}
                  <span
                    className={`rounded-full px-2 py-0.5 text-[10.5px] font-bold ${
                      item.isAvailable
                        ? 'bg-[#E8F2D8] text-[#5B8A3C] dark:bg-[#222B25] dark:text-[#8EB665]'
                        : 'bg-[#FFF1F0] text-[#FF453A] dark:bg-[#3B2220]'
                    }`}
                  >
                    {item.isAvailable ? 'In Stock' : 'Archived'}
                  </span>
                </div>
              </div>
            </div>
          ))}
        </div>

        {/* Modal: Add or Edit Store Item */}
        {(isAddModalOpen || isEditModalOpen) && (
          <div className="fixed inset-0 z-50 flex items-center justify-center bg-black/50 p-4 backdrop-blur-xs">
            <div className="w-full max-w-lg rounded-3xl border border-[#E2E8DF] dark:border-[#2E3B32] bg-white dark:bg-[#1B231D] p-6 shadow-xl">
              <div className="flex items-center justify-between border-b border-[#E2E8DF] dark:border-[#2E3B32] pb-3">
                <h3 className="text-base font-bold text-[#151C16] dark:text-[#F0F4E8]">
                  {isEditModalOpen ? 'Edit Store Product' : 'Add Store Product'}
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

              <form onSubmit={handleSaveItem} className="mt-4 space-y-4 text-xs">
                <div>
                  <label className="font-semibold text-[#5F7362] dark:text-[#9BAE9A]">Product Title</label>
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
                          category: e.target.value as StoreItemDTO['category'],
                        })
                      }
                      className="mt-1.5 w-full rounded-xl border border-[#E2E8DF] dark:border-[#2E3B32] bg-[#F6F8F5] dark:bg-[#222B25] p-2.5 text-xs text-[#151C16] dark:text-[#F0F4E8] outline-none focus:border-[#5B8A3C]"
                    >
                      <option value="boosters">Boosters</option>
                      <option value="apparel">Apparel</option>
                      <option value="themes">Themes</option>
                      <option value="crests">Crests</option>
                      <option value="vouchers">Vouchers</option>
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

                <div>
                  <label className="font-semibold text-[#5F7362] dark:text-[#9BAE9A]">Description</label>
                  <textarea
                    rows={2}
                    required
                    value={formData.description}
                    onChange={(e) => setFormData({ ...formData, description: e.target.value })}
                    className="mt-1.5 w-full rounded-xl border border-[#E2E8DF] dark:border-[#2E3B32] bg-[#F6F8F5] dark:bg-[#222B25] p-2.5 text-xs text-[#151C16] dark:text-[#F0F4E8] outline-none focus:border-[#5B8A3C]"
                  />
                </div>

                <div>
                  <label className="font-semibold text-[#5F7362] dark:text-[#9BAE9A]">
                    Perks (comma separated)
                  </label>
                  <input
                    type="text"
                    required
                    value={formData.perksText}
                    onChange={(e) => setFormData({ ...formData, perksText: e.target.value })}
                    className="mt-1.5 w-full rounded-xl border border-[#E2E8DF] dark:border-[#2E3B32] bg-[#F6F8F5] dark:bg-[#222B25] p-2.5 text-xs text-[#151C16] dark:text-[#F0F4E8] outline-none focus:border-[#5B8A3C]"
                  />
                </div>

                <div className="flex items-center gap-6 pt-1">
                  <label className="flex items-center gap-2 cursor-pointer font-semibold text-[#151C16] dark:text-[#F0F4E8]">
                    <input
                      type="checkbox"
                      checked={formData.isAvailable}
                      onChange={(e) => setFormData({ ...formData, isAvailable: e.target.checked })}
                      className="rounded border-[#E2E8DF] text-[#5B8A3C]"
                    />
                    <span>Available in Store</span>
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
                    {isEditModalOpen ? 'Save Product' : 'Add to Catalog'}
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
