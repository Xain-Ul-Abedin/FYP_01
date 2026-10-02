'use client';

import React, { useState, useEffect, useRef } from 'react';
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
  Upload,
  Image as ImageIcon,
  DollarSign,
  Package,
  TrendingUp,
  Tag,
  Eye,
  Sliders,
} from 'lucide-react';

export default function StorePage() {
  const [items, setItems] = useState<StoreItemDTO[]>([]);
  const [loading, setLoading] = useState(true);
  const [search, setSearch] = useState('');
  const [categoryFilter, setCategoryFilter] = useState('All');

  // Modals & Drawers
  const [selectedItem, setSelectedItem] = useState<StoreItemDTO | null>(null);
  const [isDetailDrawerOpen, setIsDetailDrawerOpen] = useState(false);
  const [isAddModalOpen, setIsAddModalOpen] = useState(false);
  const [isEditModalOpen, setIsEditModalOpen] = useState(false);

  // Form State with full required fields
  const [formData, setFormData] = useState<{
    title: string;
    subtitle: string;
    category: StoreItemDTO['category'];
    sparksCost: number;
    priceUsd: number;
    iconType: string;
    imageUrl: string;
    description: string;
    perksText: string;
    stockQuantity: number;
    isAvailable: boolean;
    isPaywallExclusive: boolean;
  }>({
    title: '',
    subtitle: '',
    category: 'boosters',
    sparksCost: 100,
    priceUsd: 0.99,
    iconType: 'bolt',
    imageUrl: '',
    description: '',
    perksText: '2x Sparks Multiplier, Daily Auto-Trigger',
    stockQuantity: 250,
    isAvailable: true,
    isPaywallExclusive: false,
  });

  const fileInputRef = useRef<HTMLInputElement | null>(null);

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

  const handleImageFileUpload = (e: React.ChangeEvent<HTMLInputElement>) => {
    const file = e.target.files?.[0];
    if (file) {
      const reader = new FileReader();
      reader.onloadend = () => {
        setFormData((prev) => ({ ...prev, imageUrl: reader.result as string }));
      };
      reader.readAsDataURL(file);
    }
  };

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
          if (selectedItem.id === json.data.id) {
            setSelectedItem(json.data);
          }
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
          setItems((prev) => [json.data, ...prev]);
          setIsAddModalOpen(false);
        }
      }
    } catch (err) {
      console.error('Error saving store item', err);
    }
  };

  const handleDeleteItem = async (id: string) => {
    if (!confirm('Are you sure you want to remove this product from the mobile store?')) return;
    try {
      const res = await fetch(`/api/admin/store?id=${id}`, { method: 'DELETE' });
      const json = await res.json();
      if (json.success) {
        setItems((prev) => prev.filter((i) => i.id !== id));
        if (selectedItem?.id === id) {
          setIsDetailDrawerOpen(false);
          setSelectedItem(null);
        }
      }
    } catch (err) {
      console.error('Error deleting item', err);
    }
  };

  const openEditModal = (item: StoreItemDTO) => {
    setSelectedItem(item);
    setFormData({
      title: item.title,
      subtitle: item.subtitle,
      category: item.category,
      sparksCost: item.sparksCost,
      priceUsd: item.priceUsd || 0.99,
      iconType: item.iconType,
      imageUrl: item.imageUrl || '',
      description: item.description,
      perksText: item.perks ? item.perks.join(', ') : '',
      stockQuantity: item.stockQuantity || 100,
      isAvailable: item.isAvailable,
      isPaywallExclusive: item.isPaywallExclusive,
    });
    setIsEditModalOpen(true);
  };

  const openDetailDrawer = (item: StoreItemDTO) => {
    setSelectedItem(item);
    setIsDetailDrawerOpen(true);
  };

  const getCategoryIcon = (category: string) => {
    switch (category) {
      case 'boosters':
        return <Zap className="h-4 w-4 text-[#FF9500]" />;
      case 'themes':
        return <Palette className="h-4 w-4 text-[#5B8A3C]" />;
      case 'badges':
        return <Award className="h-4 w-4 text-[#32ADE6]" />;
      case 'perks':
        return <Coffee className="h-4 w-4 text-[#FF6B6B]" />;
      case 'avatar':
        return <Shirt className="h-4 w-4 text-[#5856D6]" />;
      default:
        return <Sparkles className="h-4 w-4 text-[#5B8A3C]" />;
    }
  };

  const filteredItems = items.filter((item) => {
    const matchesSearch =
      item.title.toLowerCase().includes(search.toLowerCase()) ||
      item.subtitle.toLowerCase().includes(search.toLowerCase()) ||
      item.description.toLowerCase().includes(search.toLowerCase());
    const matchesCat = categoryFilter === 'All' || item.category === categoryFilter;
    return matchesSearch && matchesCat;
  });

  const totalSales = items.reduce((acc, i) => acc + (i.salesCount || 0), 0);
  const totalVolumeSparks = items.reduce((acc, i) => acc + (i.salesCount || 0) * (i.sparksCost || 0), 0);

  return (
    <AdminShell
      title="Sparks Store & Economy Manager"
      subtitle="Catalog Governance, Image Asset Uploads, Pricing Modifiers & VIP Pro Paywalls"
      onRefresh={fetchItems}
      isRefreshing={loading}
    >
      <div className="space-y-8">
        {/* 1. Metric KPI Strip */}
        <div className="grid grid-cols-1 gap-5 sm:grid-cols-4">
          <MetricCard
            title="Catalog Items"
            value={items.length.toString()}
            subtitle="Active Boosters & Perks"
            isImportant={true}
            icon={Sparkles}
            iconColor="#5B8A3C"
          />
          <MetricCard
            title="Total Redemptions"
            value={totalSales.toLocaleString()}
            subtitle="Student Purchases"
            icon={Package}
            iconColor="#32ADE6"
          />
          <MetricCard
            title="Economy Volume"
            value={`${totalVolumeSparks.toLocaleString()} Sparks`}
            subtitle="Gross Sparks Spent"
            icon={TrendingUp}
            iconColor="#FF9500"
          />
          <MetricCard
            title="VIP Pro Paywalled"
            value={items.filter((i) => i.isPaywallExclusive).length.toString()}
            subtitle="Exclusive Drops"
            icon={Lock}
            iconColor="#5856D6"
          />
        </div>

        {/* 2. Action & Filter Bar */}
        <div className="flex flex-col sm:flex-row items-stretch sm:items-center justify-between gap-4 rounded-2xl border border-[#E2E8DF] dark:border-[#2E3B32] bg-white dark:bg-[#1B231D] p-4 shadow-sm">
          <div className="flex flex-1 items-center gap-3">
            <div className="relative flex-1">
              <Search className="absolute left-3.5 top-1/2 h-4 w-4 -translate-y-1/2 text-[#5F7362] dark:text-[#9BAE9A]" />
              <input
                type="text"
                value={search}
                onChange={(e) => setSearch(e.target.value)}
                placeholder="Search products by title, perk, or description..."
                className="w-full rounded-xl border border-[#E2E8DF] dark:border-[#2E3B32] bg-[#F6F8F5] dark:bg-[#222B25] pl-10 pr-4 py-2.5 text-xs text-[#151C16] dark:text-[#F0F4E8] placeholder-[#5F7362]/60 dark:placeholder-[#9BAE9A]/60 outline-none transition-all focus:border-[#5B8A3C]"
              />
            </div>

            {/* Category Filter Chips */}
            <div className="flex items-center gap-1.5 overflow-x-auto">
              {['All', 'boosters', 'themes', 'badges', 'perks', 'avatar'].map((cat) => (
                <button
                  key={cat}
                  onClick={() => setCategoryFilter(cat)}
                  className={`rounded-xl px-3 py-2 text-xs font-semibold capitalize transition-all ${
                    categoryFilter === cat
                      ? 'bg-[#5B8A3C] text-white shadow-xs'
                      : 'border border-[#E2E8DF] dark:border-[#2E3B32] bg-[#F6F8F5] dark:bg-[#222B25] text-[#5F7362] dark:text-[#9BAE9A] hover:border-[#5B8A3C]'
                  }`}
                >
                  {cat}
                </button>
              ))}
            </div>
          </div>

          <button
            onClick={() => {
              setFormData({
                title: '',
                subtitle: '',
                category: 'boosters',
                sparksCost: 100,
                priceUsd: 0.99,
                iconType: 'bolt',
                imageUrl: '',
                description: '',
                perksText: 'Momentum multiplier, Daily auto-activation',
                stockQuantity: 250,
                isAvailable: true,
                isPaywallExclusive: false,
              });
              setIsAddModalOpen(true);
            }}
            className="flex h-10 items-center justify-center gap-2 rounded-xl bg-[#5B8A3C] px-4 text-xs font-bold text-white hover:bg-[#4d7532] transition-colors shadow-sm"
          >
            <Plus className="h-4 w-4" />
            <span>Add Product</span>
          </button>
        </div>

        {/* 3. Products Grid */}
        <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-6">
          {filteredItems.map((item) => (
            <div
              key={item.id}
              onClick={() => openDetailDrawer(item)}
              className="group cursor-pointer rounded-3xl border border-[#E2E8DF] dark:border-[#2E3B32] bg-white dark:bg-[#1B231D] p-6 shadow-sm hover:border-[#5B8A3C] dark:hover:border-[#8EB665] transition-all flex flex-col justify-between"
            >
              <div>
                {/* Header Strip */}
                <div className="flex items-start justify-between border-b border-[#E2E8DF] dark:border-[#2E3B32] pb-4">
                  <div className="flex items-center gap-3">
                    {/* Visual Preview / Thumbnail */}
                    <div className="relative flex h-14 w-14 items-center justify-center rounded-2xl bg-[#F6F8F5] dark:bg-[#222B25] border border-[#E2E8DF] dark:border-[#2E3B32] overflow-hidden">
                      {item.imageUrl ? (
                        <img
                          src={item.imageUrl}
                          alt={item.title}
                          className="h-full w-full object-cover"
                        />
                      ) : (
                        getCategoryIcon(item.category)
                      )}
                    </div>

                    <div>
                      <div className="flex items-center gap-1.5">
                        <span className="text-[10px] font-bold uppercase tracking-wider text-[#5B8A3C] dark:text-[#8EB665]">
                          {item.category}
                        </span>
                        {item.isPaywallExclusive && (
                          <span className="inline-flex items-center gap-0.5 rounded-full bg-[#5856D6]/10 px-1.5 py-0.2 text-[9.5px] font-bold text-[#5856D6] border border-[#5856D6]/30">
                            <Lock className="h-2.5 w-2.5" />
                            <span>VIP</span>
                          </span>
                        )}
                      </div>
                      <h3 className="text-base font-bold text-[#151C16] dark:text-[#F0F4E8] group-hover:text-[#5B8A3C] transition-colors">
                        {item.title}
                      </h3>
                      <p className="text-xs text-[#5F7362] dark:text-[#9BAE9A]">
                        {item.subtitle}
                      </p>
                    </div>
                  </div>

                  <div className="flex items-center gap-1" onClick={(e) => e.stopPropagation()}>
                    <button
                      onClick={() => openEditModal(item)}
                      className="rounded-lg p-1.5 text-[#5F7362] dark:text-[#9BAE9A] hover:bg-[#F6F8F5] dark:hover:bg-[#222B25] hover:text-[#5B8A3C]"
                      title="Edit Product"
                    >
                      <Edit className="h-4 w-4" />
                    </button>
                    <button
                      onClick={() => handleDeleteItem(item.id)}
                      className="rounded-lg p-1.5 text-[#5F7362] dark:text-[#9BAE9A] hover:bg-[#FFF1F0] dark:hover:bg-[#3B2220] hover:text-[#FF453A]"
                      title="Delete Product"
                    >
                      <Trash2 className="h-4 w-4" />
                    </button>
                  </div>
                </div>

                <p className="mt-4 text-xs text-[#5F7362] dark:text-[#9BAE9A] line-clamp-2 leading-relaxed">
                  {item.description}
                </p>

                {/* Perks Pills */}
                {item.perks && item.perks.length > 0 && (
                  <div className="mt-3 flex flex-wrap gap-1.5">
                    {item.perks.slice(0, 2).map((perk, idx) => (
                      <span
                        key={idx}
                        className="inline-flex items-center gap-1 rounded-lg bg-[#F6F8F5] dark:bg-[#222B25] px-2 py-1 text-[10.5px] font-semibold text-[#151C16] dark:text-[#F0F4E8] border border-[#E2E8DF] dark:border-[#2E3B32]"
                      >
                        <CheckCircle2 className="h-3 w-3 text-[#5B8A3C]" />
                        <span>{perk}</span>
                      </span>
                    ))}
                  </div>
                )}
              </div>

              {/* Price & Sales Footer */}
              <div className="mt-5 flex items-center justify-between border-t border-[#E2E8DF] dark:border-[#2E3B32] pt-3 text-xs">
                <div className="flex items-center gap-2">
                  <span className="flex items-center gap-1 font-extrabold text-[#5856D6] text-sm">
                    <Sparkles className="h-3.5 w-3.5" />
                    <span>{item.sparksCost}</span>
                  </span>
                  <span className="text-[11px] font-semibold text-[#5F7362] dark:text-[#9BAE9A]">
                    (${item.priceUsd ?? '0.99'})
                  </span>
                </div>

                <div className="flex items-center gap-3 text-[#5F7362] dark:text-[#9BAE9A]">
                  <span className="text-[11px]">
                    Sales: <strong>{item.salesCount || 0}</strong>
                  </span>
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

        {/* 4. Product Detail Drawer */}
        {isDetailDrawerOpen && selectedItem && (
          <div className="fixed inset-0 z-50 flex justify-end bg-black/40 backdrop-blur-xs">
            <div className="h-full w-full max-w-md bg-white dark:bg-[#1B231D] p-6 shadow-2xl overflow-y-auto border-l border-[#E2E8DF] dark:border-[#2E3B32] flex flex-col justify-between">
              <div>
                <div className="flex items-center justify-between border-b border-[#E2E8DF] dark:border-[#2E3B32] pb-4">
                  <div className="flex items-center gap-2">
                    <Tag className="h-5 w-5 text-[#5B8A3C]" />
                    <h3 className="text-lg font-bold text-[#151C16] dark:text-[#F0F4E8]">
                      Product Telemetry
                    </h3>
                  </div>
                  <button
                    onClick={() => setIsDetailDrawerOpen(false)}
                    className="rounded-lg p-1.5 text-[#5F7362] dark:text-[#9BAE9A] hover:bg-[#F6F8F5] dark:hover:bg-[#222B25]"
                  >
                    <X className="h-5 w-5" />
                  </button>
                </div>

                {/* Hero Visual Card */}
                <div className="mt-5 rounded-2xl border border-[#E2E8DF] dark:border-[#2E3B32] bg-[#F6F8F5] dark:bg-[#222B25] p-5 text-center">
                  <div className="mx-auto h-24 w-24 rounded-2xl bg-white dark:bg-[#1B231D] border border-[#E2E8DF] dark:border-[#2E3B32] overflow-hidden flex items-center justify-center shadow-xs">
                    {selectedItem.imageUrl ? (
                      <img
                        src={selectedItem.imageUrl}
                        alt={selectedItem.title}
                        className="h-full w-full object-cover"
                      />
                    ) : (
                      getCategoryIcon(selectedItem.category)
                    )}
                  </div>
                  <h4 className="mt-3 text-lg font-bold text-[#151C16] dark:text-[#F0F4E8]">
                    {selectedItem.title}
                  </h4>
                  <p className="text-xs text-[#5F7362] dark:text-[#9BAE9A]">
                    {selectedItem.subtitle}
                  </p>
                </div>

                {/* Key Metrics Grid */}
                <div className="mt-5 grid grid-cols-2 gap-3 text-xs">
                  <div className="rounded-xl border border-[#E2E8DF] dark:border-[#2E3B32] bg-white dark:bg-[#1B231D] p-3 text-center">
                    <span className="text-[#5F7362] dark:text-[#9BAE9A]">Price (Sparks)</span>
                    <p className="mt-1 text-lg font-bold text-[#5856D6]">{selectedItem.sparksCost}</p>
                  </div>
                  <div className="rounded-xl border border-[#E2E8DF] dark:border-[#2E3B32] bg-white dark:bg-[#1B231D] p-3 text-center">
                    <span className="text-[#5F7362] dark:text-[#9BAE9A]">Cash Value</span>
                    <p className="mt-1 text-lg font-bold text-[#5B8A3C]">${selectedItem.priceUsd ?? 0.99}</p>
                  </div>
                  <div className="rounded-xl border border-[#E2E8DF] dark:border-[#2E3B32] bg-white dark:bg-[#1B231D] p-3 text-center">
                    <span className="text-[#5F7362] dark:text-[#9BAE9A]">Stock Units</span>
                    <p className="mt-1 text-lg font-bold text-[#151C16] dark:text-[#F0F4E8]">
                      {selectedItem.stockQuantity ?? 100}
                    </p>
                  </div>
                  <div className="rounded-xl border border-[#E2E8DF] dark:border-[#2E3B32] bg-white dark:bg-[#1B231D] p-3 text-center">
                    <span className="text-[#5F7362] dark:text-[#9BAE9A]">Total Sold</span>
                    <p className="mt-1 text-lg font-bold text-[#FF9500]">{selectedItem.salesCount ?? 0}</p>
                  </div>
                </div>

                {/* Description & Perks */}
                <div className="mt-5 space-y-3 text-xs">
                  <div className="rounded-xl border border-[#E2E8DF] dark:border-[#2E3B32] p-3.5">
                    <span className="font-bold text-[#151C16] dark:text-[#F0F4E8]">Description</span>
                    <p className="mt-1 text-[#5F7362] dark:text-[#9BAE9A] leading-relaxed">
                      {selectedItem.description}
                    </p>
                  </div>

                  <div className="rounded-xl border border-[#E2E8DF] dark:border-[#2E3B32] p-3.5">
                    <span className="font-bold text-[#151C16] dark:text-[#F0F4E8]">Configured Perks</span>
                    <ul className="mt-2 space-y-1.5">
                      {selectedItem.perks?.map((perk, i) => (
                        <li key={i} className="flex items-center gap-1.5 text-[#5F7362] dark:text-[#9BAE9A]">
                          <CheckCircle2 className="h-3.5 w-3.5 text-[#5B8A3C]" />
                          <span>{perk}</span>
                        </li>
                      ))}
                    </ul>
                  </div>
                </div>
              </div>

              <div className="mt-6 flex items-center gap-3 border-t border-[#E2E8DF] dark:border-[#2E3B32] pt-4">
                <button
                  onClick={() => {
                    setIsDetailDrawerOpen(false);
                    openEditModal(selectedItem);
                  }}
                  className="flex-1 rounded-xl bg-[#5B8A3C] py-2.5 text-xs font-bold text-white hover:bg-[#4d7532] transition-colors shadow-sm"
                >
                  Edit Product
                </button>
                <button
                  onClick={() => handleDeleteItem(selectedItem.id)}
                  className="rounded-xl border border-[#FF453A]/30 bg-[#FFF1F0] dark:bg-[#3B2220] px-4 py-2.5 text-xs font-bold text-[#FF453A] hover:bg-[#FF453A] hover:text-white transition-colors"
                >
                  Delete
                </button>
              </div>
            </div>
          </div>
        )}

        {/* 5. Add / Edit Product Modal with Image Upload */}
        {(isAddModalOpen || isEditModalOpen) && (
          <div className="fixed inset-0 z-50 flex items-center justify-center bg-black/40 backdrop-blur-xs p-4">
            <div className="w-full max-w-lg rounded-3xl bg-white dark:bg-[#1B231D] p-6 shadow-2xl border border-[#E2E8DF] dark:border-[#2E3B32] max-h-[90vh] overflow-y-auto">
              <div className="flex items-center justify-between border-b border-[#E2E8DF] dark:border-[#2E3B32] pb-4">
                <h3 className="text-base font-bold text-[#151C16] dark:text-[#F0F4E8]">
                  {isEditModalOpen ? 'Edit Store Product' : 'Add New Store Product'}
                </h3>
                <button
                  onClick={() => {
                    setIsAddModalOpen(false);
                    setIsEditModalOpen(false);
                  }}
                  className="rounded-lg p-1.5 text-[#5F7362] dark:text-[#9BAE9A] hover:bg-[#F6F8F5] dark:hover:bg-[#222B25]"
                >
                  <X className="h-5 w-5" />
                </button>
              </div>

              <form onSubmit={handleSaveItem} className="mt-5 space-y-4 text-xs">
                {/* Product Title & Subtitle */}
                <div className="grid grid-cols-2 gap-3">
                  <div>
                    <label className="font-semibold text-[#151C16] dark:text-[#F0F4E8]">
                      Product Title *
                    </label>
                    <input
                      type="text"
                      required
                      value={formData.title}
                      onChange={(e) => setFormData({ ...formData, title: e.target.value })}
                      placeholder="e.g. Focus Booster Elixir"
                      className="mt-1 w-full rounded-xl border border-[#E2E8DF] dark:border-[#2E3B32] bg-[#F6F8F5] dark:bg-[#222B25] px-3.5 py-2.5 text-xs text-[#151C16] dark:text-[#F0F4E8] outline-none focus:border-[#5B8A3C]"
                    />
                  </div>
                  <div>
                    <label className="font-semibold text-[#151C16] dark:text-[#F0F4E8]">
                      Subtitle / Tagline *
                    </label>
                    <input
                      type="text"
                      required
                      value={formData.subtitle}
                      onChange={(e) => setFormData({ ...formData, subtitle: e.target.value })}
                      placeholder="e.g. 2x Sparks Multiplier"
                      className="mt-1 w-full rounded-xl border border-[#E2E8DF] dark:border-[#2E3B32] bg-[#F6F8F5] dark:bg-[#222B25] px-3.5 py-2.5 text-xs text-[#151C16] dark:text-[#F0F4E8] outline-none focus:border-[#5B8A3C]"
                    />
                  </div>
                </div>

                {/* Category & Pricing */}
                <div className="grid grid-cols-3 gap-3">
                  <div>
                    <label className="font-semibold text-[#151C16] dark:text-[#F0F4E8]">
                      Category *
                    </label>
                    <select
                      value={formData.category}
                      onChange={(e) =>
                        setFormData({ ...formData, category: e.target.value as any })
                      }
                      className="mt-1 w-full rounded-xl border border-[#E2E8DF] dark:border-[#2E3B32] bg-[#F6F8F5] dark:bg-[#222B25] px-3 py-2.5 text-xs text-[#151C16] dark:text-[#F0F4E8] outline-none focus:border-[#5B8A3C]"
                    >
                      <option value="boosters">Boosters</option>
                      <option value="themes">Themes</option>
                      <option value="badges">Badges</option>
                      <option value="perks">Perks</option>
                      <option value="avatar">Avatar</option>
                    </select>
                  </div>

                  <div>
                    <label className="font-semibold text-[#151C16] dark:text-[#F0F4E8]">
                      Sparks Price *
                    </label>
                    <input
                      type="number"
                      required
                      min={0}
                      value={formData.sparksCost}
                      onChange={(e) =>
                        setFormData({ ...formData, sparksCost: Number(e.target.value) })
                      }
                      className="mt-1 w-full rounded-xl border border-[#E2E8DF] dark:border-[#2E3B32] bg-[#F6F8F5] dark:bg-[#222B25] px-3.5 py-2.5 text-xs text-[#151C16] dark:text-[#F0F4E8] outline-none focus:border-[#5B8A3C]"
                    />
                  </div>

                  <div>
                    <label className="font-semibold text-[#151C16] dark:text-[#F0F4E8]">
                      Cash USD ($)
                    </label>
                    <input
                      type="number"
                      step="0.01"
                      min={0}
                      value={formData.priceUsd}
                      onChange={(e) =>
                        setFormData({ ...formData, priceUsd: Number(e.target.value) })
                      }
                      className="mt-1 w-full rounded-xl border border-[#E2E8DF] dark:border-[#2E3B32] bg-[#F6F8F5] dark:bg-[#222B25] px-3.5 py-2.5 text-xs text-[#151C16] dark:text-[#F0F4E8] outline-none focus:border-[#5B8A3C]"
                    />
                  </div>
                </div>

                {/* Image Upload & URL Section */}
                <div className="rounded-2xl border border-[#E2E8DF] dark:border-[#2E3B32] bg-[#F6F8F5] dark:bg-[#222B25] p-3.5 space-y-3">
                  <div className="flex items-center justify-between">
                    <label className="font-bold text-[#151C16] dark:text-[#F0F4E8] flex items-center gap-1.5">
                      <ImageIcon className="h-4 w-4 text-[#5B8A3C]" />
                      <span>Product Visual Asset (Image / Icon)</span>
                    </label>
                    {formData.imageUrl && (
                      <button
                        type="button"
                        onClick={() => setFormData({ ...formData, imageUrl: '' })}
                        className="text-[11px] text-[#FF453A] font-semibold hover:underline"
                      >
                        Remove Image
                      </button>
                    )}
                  </div>

                  <div className="flex items-center gap-3">
                    {/* Thumbnail Preview */}
                    <div className="h-16 w-16 rounded-xl border border-[#E2E8DF] dark:border-[#2E3B32] bg-white dark:bg-[#1B231D] flex items-center justify-center overflow-hidden shrink-0">
                      {formData.imageUrl ? (
                        <img
                          src={formData.imageUrl}
                          alt="Preview"
                          className="h-full w-full object-cover"
                        />
                      ) : (
                        <ImageIcon className="h-6 w-6 text-[#5F7362]" />
                      )}
                    </div>

                    <div className="flex-1 space-y-2">
                      <input
                        type="file"
                        ref={fileInputRef}
                        onChange={handleImageFileUpload}
                        accept="image/*"
                        className="hidden"
                      />
                      <button
                        type="button"
                        onClick={() => fileInputRef.current?.click()}
                        className="flex w-full items-center justify-center gap-2 rounded-xl bg-white dark:bg-[#1B231D] border border-[#E2E8DF] dark:border-[#2E3B32] py-2 text-xs font-semibold text-[#151C16] dark:text-[#F0F4E8] hover:border-[#5B8A3C] transition-colors"
                      >
                        <Upload className="h-3.5 w-3.5 text-[#5B8A3C]" />
                        <span>Upload Custom Image File</span>
                      </button>

                      <input
                        type="text"
                        value={formData.imageUrl}
                        onChange={(e) => setFormData({ ...formData, imageUrl: e.target.value })}
                        placeholder="Or paste image URL (e.g. /images/elements/shield_booster.png)"
                        className="w-full rounded-lg border border-[#E2E8DF] dark:border-[#2E3B32] bg-white dark:bg-[#1B231D] px-2.5 py-1.5 text-[11px] text-[#151C16] dark:text-[#F0F4E8] outline-none"
                      />
                    </div>
                  </div>
                </div>

                {/* Description */}
                <div>
                  <label className="font-semibold text-[#151C16] dark:text-[#F0F4E8]">
                    Description *
                  </label>
                  <textarea
                    required
                    rows={2}
                    value={formData.description}
                    onChange={(e) => setFormData({ ...formData, description: e.target.value })}
                    placeholder="Describe how this store item helps students..."
                    className="mt-1 w-full rounded-xl border border-[#E2E8DF] dark:border-[#2E3B32] bg-[#F6F8F5] dark:bg-[#222B25] p-3 text-xs text-[#151C16] dark:text-[#F0F4E8] outline-none focus:border-[#5B8A3C]"
                  />
                </div>

                {/* Perks Comma Separated */}
                <div>
                  <label className="font-semibold text-[#151C16] dark:text-[#F0F4E8]">
                    Perks List (comma-separated) *
                  </label>
                  <input
                    type="text"
                    required
                    value={formData.perksText}
                    onChange={(e) => setFormData({ ...formData, perksText: e.target.value })}
                    placeholder="e.g. Double sparks on Pomodoro, Auto-midnight protection"
                    className="mt-1 w-full rounded-xl border border-[#E2E8DF] dark:border-[#2E3B32] bg-[#F6F8F5] dark:bg-[#222B25] px-3.5 py-2.5 text-xs text-[#151C16] dark:text-[#F0F4E8] outline-none focus:border-[#5B8A3C]"
                  />
                </div>

                {/* Stock Quantity & Toggles */}
                <div className="grid grid-cols-3 gap-3 items-center">
                  <div>
                    <label className="font-semibold text-[#151C16] dark:text-[#F0F4E8]">
                      Stock Units
                    </label>
                    <input
                      type="number"
                      min={1}
                      value={formData.stockQuantity}
                      onChange={(e) =>
                        setFormData({ ...formData, stockQuantity: Number(e.target.value) })
                      }
                      className="mt-1 w-full rounded-xl border border-[#E2E8DF] dark:border-[#2E3B32] bg-[#F6F8F5] dark:bg-[#222B25] px-3 py-2 text-xs text-[#151C16] dark:text-[#F0F4E8] outline-none"
                    />
                  </div>

                  <div className="flex items-center gap-2 pt-4">
                    <input
                      type="checkbox"
                      id="isPaywall"
                      checked={formData.isPaywallExclusive}
                      onChange={(e) =>
                        setFormData({ ...formData, isPaywallExclusive: e.target.checked })
                      }
                      className="h-4 w-4 rounded-md accent-[#5856D6]"
                    />
                    <label htmlFor="isPaywall" className="font-semibold text-[#151C16] dark:text-[#F0F4E8] cursor-pointer">
                      VIP Pro Only
                    </label>
                  </div>

                  <div className="flex items-center gap-2 pt-4">
                    <input
                      type="checkbox"
                      id="isAvail"
                      checked={formData.isAvailable}
                      onChange={(e) =>
                        setFormData({ ...formData, isAvailable: e.target.checked })
                      }
                      className="h-4 w-4 rounded-md accent-[#5B8A3C]"
                    />
                    <label htmlFor="isAvail" className="font-semibold text-[#151C16] dark:text-[#F0F4E8] cursor-pointer">
                      In Stock
                    </label>
                  </div>
                </div>

                <div className="mt-6 flex items-center justify-end gap-3 border-t border-[#E2E8DF] dark:border-[#2E3B32] pt-4">
                  <button
                    type="button"
                    onClick={() => {
                      setIsAddModalOpen(false);
                      setIsEditModalOpen(false);
                    }}
                    className="rounded-xl border border-[#E2E8DF] dark:border-[#2E3B32] px-4 py-2.5 text-xs font-semibold text-[#5F7362] dark:text-[#9BAE9A]"
                  >
                    Cancel
                  </button>
                  <button
                    type="submit"
                    className="rounded-xl bg-[#5B8A3C] px-5 py-2.5 text-xs font-bold text-white hover:bg-[#4d7532] shadow-sm transition-colors"
                  >
                    {isEditModalOpen ? 'Save Changes' : 'Create Product'}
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
