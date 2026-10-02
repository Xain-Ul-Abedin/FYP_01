'use client';

import React, { useState, useEffect } from 'react';
import AdminShell from '@/components/AdminShell';
import MetricCard from '@/components/MetricCard';
import { InstitutionDTO } from '@/services/institutionService';
import {
  Building2,
  Search,
  Plus,
  School,
  MapPin,
  Mail,
  Globe,
  Users,
  Layers,
  Edit,
  Trash2,
  CheckCircle2,
  Clock,
  RefreshCw,
  X,
  ExternalLink,
} from 'lucide-react';

export default function InstitutionsPage() {
  const [institutions, setInstitutions] = useState<InstitutionDTO[]>([]);
  const [loading, setLoading] = useState(true);
  const [search, setSearch] = useState('');
  
  // Modals
  const [selectedInst, setSelectedInst] = useState<InstitutionDTO | null>(null);
  const [isAddModalOpen, setIsAddModalOpen] = useState(false);
  const [isEditModalOpen, setIsEditModalOpen] = useState(false);

  // Form State
  const [formData, setFormData] = useState({
    code: '',
    name: '',
    campusCity: '',
    domain: '',
    departmentsText: '',
    maxCapacity: 3000,
    contactEmail: '',
    status: 'active' as const,
  });

  const fetchInstitutions = async () => {
    setLoading(true);
    try {
      const res = await fetch('/api/admin/institutions');
      const json = await res.json();
      if (json.success) {
        setInstitutions(json.data);
      }
    } catch (err) {
      console.error('Failed to load institutions', err);
    } finally {
      setLoading(false);
    }
  };

  useEffect(() => {
    fetchInstitutions();
  }, []);

  const handleCreateInstitution = async (e: React.FormEvent) => {
    e.preventDefault();
    try {
      const payload = {
        code: formData.code,
        name: formData.name,
        campusCity: formData.campusCity,
        domain: formData.domain,
        departments: formData.departmentsText.split(',').map((d) => d.trim()).filter(Boolean),
        maxCapacity: Number(formData.maxCapacity),
        contactEmail: formData.contactEmail,
        status: formData.status,
      };

      const res = await fetch('/api/admin/institutions', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify(payload),
      });
      const json = await res.json();
      if (json.success) {
        setInstitutions((prev) => [...prev, json.data]);
        setIsAddModalOpen(false);
      }
    } catch (err) {
      console.error('Error creating campus', err);
    }
  };

  const handleUpdateInstitution = async (e: React.FormEvent) => {
    e.preventDefault();
    if (!selectedInst) return;
    try {
      const payload = {
        id: selectedInst.id,
        code: formData.code,
        name: formData.name,
        campusCity: formData.campusCity,
        domain: formData.domain,
        departments: formData.departmentsText.split(',').map((d) => d.trim()).filter(Boolean),
        maxCapacity: Number(formData.maxCapacity),
        contactEmail: formData.contactEmail,
        status: formData.status,
      };

      const res = await fetch('/api/admin/institutions', {
        method: 'PUT',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify(payload),
      });
      const json = await res.json();
      if (json.success) {
        setInstitutions((prev) =>
          prev.map((i) => (i.id === selectedInst.id ? json.data : i))
        );
        setIsEditModalOpen(false);
      }
    } catch (err) {
      console.error('Error updating campus', err);
    }
  };

  const handleDeleteInstitution = async (id: string) => {
    if (!window.confirm('Are you sure you want to remove this campus from the multi-tenant registry?')) return;
    try {
      const res = await fetch(`/api/admin/institutions?id=${id}`, {
        method: 'DELETE',
      });
      const json = await res.json();
      if (json.success) {
        setInstitutions((prev) => prev.filter((i) => i.id !== id));
      }
    } catch (err) {
      console.error('Error deleting institution', err);
    }
  };

  const filteredInstitutions = institutions.filter(
    (i) =>
      i.name.toLowerCase().includes(search.toLowerCase()) ||
      i.code.toLowerCase().includes(search.toLowerCase()) ||
      i.campusCity.toLowerCase().includes(search.toLowerCase()) ||
      i.domain.toLowerCase().includes(search.toLowerCase())
  );

  const totalCampuses = institutions.length;
  const totalCapacity = institutions.reduce((sum, i) => sum + i.maxCapacity, 0);
  const totalEnrolled = institutions.reduce((sum, i) => sum + i.enrolledStudentsCount, 0);
  const avgUtilization = totalCapacity > 0 ? Math.round((totalEnrolled / totalCapacity) * 100) : 0;

  return (
    <AdminShell>
      <div className="space-y-6">
        {/* Header */}
        <div className="flex flex-col gap-4 sm:flex-row sm:items-center sm:justify-between">
          <div>
            <h1 className="font-bubble text-2xl font-bold tracking-tight text-[#F0F4E8] sm:text-3xl">
              Institutions & Campuses Registry
            </h1>
            <p className="text-xs text-[#9BAE9A]">
              Multi-tenant university partitions, academic domain allowlists, and scholar quota metrics.
            </p>
          </div>
          <div className="flex items-center gap-3">
            <button
              onClick={() => fetchInstitutions()}
              className="flex items-center gap-2 rounded-xl border border-[#2E3B32] bg-[#1B231D] px-3.5 py-2 text-xs font-semibold text-[#9BAE9A] hover:text-[#F0F4E8]"
            >
              <RefreshCw className={`h-3.5 w-3.5 ${loading ? 'animate-spin' : ''}`} />
              <span>Refresh</span>
            </button>
            <button
              onClick={() => {
                setFormData({
                  code: '',
                  name: '',
                  campusCity: 'Lahore',
                  domain: 'university.edu.pk',
                  departmentsText: 'Software Engineering, Computer Science, Data Science',
                  maxCapacity: 3000,
                  contactEmail: 'admin@university.edu.pk',
                  status: 'active',
                });
                setIsAddModalOpen(true);
              }}
              className="flex items-center gap-2 rounded-xl bg-[#8EB665] px-4 py-2 text-xs font-bold text-[#131715] shadow-md shadow-[#8EB665]/20 hover:bg-[#7ea457]"
            >
              <Plus className="h-4 w-4" />
              <span>Onboard Campus</span>
            </button>
          </div>
        </div>

        {/* KPIs */}
        <div className="grid grid-cols-1 gap-4 sm:grid-cols-2 lg:grid-cols-4">
          <MetricCard
            title="Registered Campuses"
            value={totalCampuses.toString()}
            subtitle="Higher Education Institutions"
            icon={Building2}
            badge="Multi-Tenant"
            badgeType="neutral"
          />
          <MetricCard
            title="Total Quota Capacity"
            value={totalCapacity.toLocaleString()}
            subtitle="Seats across all partitions"
            icon={Users}
            badge="Distributed"
            badgeType="positive"
          />
          <MetricCard
            title="Enrolled Scholars"
            value={totalEnrolled.toLocaleString()}
            subtitle="Active student cohort"
            icon={School}
            badge="+18% YoY"
            badgeType="positive"
          />
          <MetricCard
            title="Average Utilization"
            value={`${avgUtilization}%`}
            subtitle="Capacity load factor"
            icon={Layers}
            badge="Optimal load"
            badgeType="positive"
          />
        </div>

        {/* Search Bar */}
        <div className="rounded-2xl border border-[#2E3B32] bg-[#1B231D] p-4 shadow-sm">
          <div className="relative">
            <Search className="absolute left-3.5 top-1/2 h-4 w-4 -translate-y-1/2 text-[#9BAE9A]" />
            <input
              type="text"
              placeholder="Search campuses by institution name, code, domain, or city..."
              value={search}
              onChange={(e) => setSearch(e.target.value)}
              className="w-full rounded-xl border border-[#2E3B32] bg-[#131715] py-2.5 pl-10 pr-4 text-xs text-[#F0F4E8] placeholder-[#9BAE9A]/60 focus:border-[#8EB665] focus:outline-none"
            />
          </div>
        </div>

        {/* Campus Bento Cards Grid */}
        <div className="grid grid-cols-1 gap-5 lg:grid-cols-2">
          {filteredInstitutions.map((inst) => {
            const utilization = Math.round((inst.enrolledStudentsCount / inst.maxCapacity) * 100);

            return (
              <div
                key={inst.id}
                className="flex flex-col justify-between rounded-2xl border border-[#2E3B32] bg-[#1B231D] p-5 shadow-sm transition-all hover:border-[#8EB665]/60"
              >
                <div>
                  {/* Top Bar */}
                  <div className="flex items-start justify-between">
                    <div className="flex items-center gap-3.5">
                      <div className="flex h-12 w-12 items-center justify-center rounded-2xl bg-gradient-to-br from-[#8EB665]/20 to-[#5B8A3C]/40 border border-[#8EB665]/40 font-bubble text-base font-bold text-[#8EB665]">
                        {inst.code}
                      </div>
                      <div>
                        <div className="flex items-center gap-2">
                          <h3 className="font-bubble text-base font-bold text-[#F0F4E8]">{inst.name}</h3>
                          <span
                            className={`rounded-full px-2 py-0.5 text-[9.5px] font-bold uppercase ${
                              inst.status === 'active'
                                ? 'bg-[#34C759]/15 text-[#34C759]'
                                : 'bg-[#FF9F0A]/15 text-[#FF9F0A]'
                            }`}
                          >
                            {inst.status}
                          </span>
                        </div>
                        <div className="mt-1 flex items-center gap-3 text-xs text-[#9BAE9A]">
                          <span className="flex items-center gap-1">
                            <MapPin className="h-3 w-3 text-[#8EB665]" />
                            {inst.campusCity}
                          </span>
                          <span className="flex items-center gap-1">
                            <Globe className="h-3 w-3 text-[#8EB665]" />
                            {inst.domain}
                          </span>
                        </div>
                      </div>
                    </div>

                    <div className="flex items-center gap-1">
                      <button
                        onClick={() => {
                          setSelectedInst(inst);
                          setFormData({
                            code: inst.code,
                            name: inst.name,
                            campusCity: inst.campusCity,
                            domain: inst.domain,
                            departmentsText: inst.departments.join(', '),
                            maxCapacity: inst.maxCapacity,
                            contactEmail: inst.contactEmail,
                            status: inst.status as any,
                          });
                          setIsEditModalOpen(true);
                        }}
                        className="rounded-lg border border-[#2E3B32] p-1.5 text-[#9BAE9A] hover:border-[#8EB665] hover:text-[#8EB665]"
                        title="Edit Institution"
                      >
                        <Edit className="h-3.5 w-3.5" />
                      </button>
                      <button
                        onClick={() => handleDeleteInstitution(inst.id)}
                        className="rounded-lg border border-[#2E3B32] p-1.5 text-[#FF453A] hover:border-[#FF453A] hover:bg-[#FF453A]/10"
                        title="Remove Institution"
                      >
                        <Trash2 className="h-3.5 w-3.5" />
                      </button>
                    </div>
                  </div>

                  {/* Capacity Progress Bar */}
                  <div className="mt-5 space-y-1.5">
                    <div className="flex items-center justify-between text-xs">
                      <span className="font-semibold text-[#9BAE9A]">Cohort Capacity:</span>
                      <span className="font-bold text-[#F0F4E8]">
                        {inst.enrolledStudentsCount} <span className="font-normal text-[#9BAE9A]">/ {inst.maxCapacity} ({utilization}%)</span>
                      </span>
                    </div>
                    <div className="h-2 w-full overflow-hidden rounded-full bg-[#131715]">
                      <div
                        className="h-full rounded-full bg-gradient-to-r from-[#8EB665] to-[#5B8A3C] transition-all duration-500"
                        style={{ width: `${Math.min(100, utilization)}%` }}
                      />
                    </div>
                  </div>

                  {/* Departments Badges */}
                  <div className="mt-4">
                    <p className="text-[10.5px] font-bold uppercase tracking-wider text-[#9BAE9A]">
                      Recognized Departments ({inst.departments.length})
                    </p>
                    <div className="mt-2 flex flex-wrap gap-1.5">
                      {inst.departments.map((dept, idx) => (
                        <span
                          key={idx}
                          className="rounded-lg border border-[#2E3B32] bg-[#131715] px-2.5 py-1 text-[11px] font-medium text-[#F0F4E8]"
                        >
                          {dept}
                        </span>
                      ))}
                    </div>
                  </div>
                </div>

                {/* Footer Info */}
                <div className="mt-5 flex items-center justify-between border-t border-[#2E3B32]/60 pt-3 text-[11px] text-[#9BAE9A]">
                  <span className="flex items-center gap-1.5">
                    <Mail className="h-3 w-3 text-[#8EB665]" />
                    {inst.contactEmail}
                  </span>
                  <span>Created: {inst.createdAt}</span>
                </div>
              </div>
            );
          })}
        </div>

        {/* Add / Edit Institution Modal */}
        {(isAddModalOpen || isEditModalOpen) && (
          <div className="fixed inset-0 z-50 flex items-center justify-center bg-black/60 backdrop-blur-sm p-4">
            <div className="w-full max-w-lg rounded-2xl border border-[#2E3B32] bg-[#1B231D] p-6 shadow-2xl">
              <div className="flex items-center justify-between border-b border-[#2E3B32] pb-4">
                <h3 className="font-bubble text-base font-bold text-[#F0F4E8]">
                  {isAddModalOpen ? 'Onboard Higher Education Campus' : 'Update Campus Partition'}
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

              <form
                onSubmit={isAddModalOpen ? handleCreateInstitution : handleUpdateInstitution}
                className="mt-4 space-y-3.5"
              >
                <div className="grid grid-cols-3 gap-3">
                  <div>
                    <label className="block text-[11px] font-semibold text-[#9BAE9A]">Campus Code</label>
                    <input
                      type="text"
                      placeholder="e.g. PTUT"
                      value={formData.code}
                      onChange={(e) => setFormData({ ...formData, code: e.target.value })}
                      className="mt-1 w-full rounded-xl border border-[#2E3B32] bg-[#131715] px-3 py-2 text-xs text-[#F0F4E8] uppercase focus:border-[#8EB665] focus:outline-none"
                      required
                    />
                  </div>
                  <div className="col-span-2">
                    <label className="block text-[11px] font-semibold text-[#9BAE9A]">Institution Name</label>
                    <input
                      type="text"
                      placeholder="e.g. Punjab Tianjin University of Technology"
                      value={formData.name}
                      onChange={(e) => setFormData({ ...formData, name: e.target.value })}
                      className="mt-1 w-full rounded-xl border border-[#2E3B32] bg-[#131715] px-3 py-2 text-xs text-[#F0F4E8] focus:border-[#8EB665] focus:outline-none"
                      required
                    />
                  </div>
                </div>

                <div className="grid grid-cols-2 gap-3">
                  <div>
                    <label className="block text-[11px] font-semibold text-[#9BAE9A]">City Location</label>
                    <input
                      type="text"
                      placeholder="e.g. Lahore"
                      value={formData.campusCity}
                      onChange={(e) => setFormData({ ...formData, campusCity: e.target.value })}
                      className="mt-1 w-full rounded-xl border border-[#2E3B32] bg-[#131715] px-3 py-2 text-xs text-[#F0F4E8] focus:border-[#8EB665] focus:outline-none"
                      required
                    />
                  </div>
                  <div>
                    <label className="block text-[11px] font-semibold text-[#9BAE9A]">Domain Allowlist</label>
                    <input
                      type="text"
                      placeholder="e.g. students.ptut.edu.pk"
                      value={formData.domain}
                      onChange={(e) => setFormData({ ...formData, domain: e.target.value })}
                      className="mt-1 w-full rounded-xl border border-[#2E3B32] bg-[#131715] px-3 py-2 text-xs text-[#F0F4E8] focus:border-[#8EB665] focus:outline-none"
                      required
                    />
                  </div>
                </div>

                <div>
                  <label className="block text-[11px] font-semibold text-[#9BAE9A]">
                    Departments (Comma separated)
                  </label>
                  <textarea
                    rows={2}
                    placeholder="Software Engineering, Computer Science, Automotive Engineering"
                    value={formData.departmentsText}
                    onChange={(e) => setFormData({ ...formData, departmentsText: e.target.value })}
                    className="mt-1 w-full rounded-xl border border-[#2E3B32] bg-[#131715] px-3 py-2 text-xs text-[#F0F4E8] focus:border-[#8EB665] focus:outline-none"
                    required
                  />
                </div>

                <div className="grid grid-cols-2 gap-3">
                  <div>
                    <label className="block text-[11px] font-semibold text-[#9BAE9A]">Max Cohort Quota</label>
                    <input
                      type="number"
                      value={formData.maxCapacity}
                      onChange={(e) => setFormData({ ...formData, maxCapacity: Number(e.target.value) })}
                      className="mt-1 w-full rounded-xl border border-[#2E3B32] bg-[#131715] px-3 py-2 text-xs text-[#F0F4E8] focus:border-[#8EB665] focus:outline-none"
                      required
                    />
                  </div>
                  <div>
                    <label className="block text-[11px] font-semibold text-[#9BAE9A]">Contact Email</label>
                    <input
                      type="email"
                      value={formData.contactEmail}
                      onChange={(e) => setFormData({ ...formData, contactEmail: e.target.value })}
                      className="mt-1 w-full rounded-xl border border-[#2E3B32] bg-[#131715] px-3 py-2 text-xs text-[#F0F4E8] focus:border-[#8EB665] focus:outline-none"
                      required
                    />
                  </div>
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
                    {isAddModalOpen ? 'Register Campus' : 'Update Registry'}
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
