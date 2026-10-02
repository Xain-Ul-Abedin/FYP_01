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
  Edit,
  Trash2,
  CheckCircle2,
  X,
  GraduationCap,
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
  const [formData, setFormData] = useState<{
    code: string;
    name: string;
    campusCity: string;
    domain: string;
    departmentsText: string;
    maxCapacity: number;
    contactEmail: string;
    status: InstitutionDTO['status'];
  }>({
    code: '',
    name: '',
    campusCity: '',
    domain: '',
    departmentsText: '',
    maxCapacity: 3000,
    contactEmail: '',
    status: 'active',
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

  const handleSaveInstitution = async (e: React.FormEvent) => {
    e.preventDefault();
    const departments = formData.departmentsText
      .split(',')
      .map((d) => d.trim())
      .filter(Boolean);

    const payload = {
      ...formData,
      departments,
    };

    try {
      if (isEditModalOpen && selectedInst) {
        const res = await fetch('/api/admin/institutions', {
          method: 'PUT',
          headers: { 'Content-Type': 'application/json' },
          body: JSON.stringify({ id: selectedInst.id, ...payload }),
        });
        const json = await res.json();
        if (json.success) {
          setInstitutions((prev) =>
            prev.map((i) => (i.id === selectedInst.id ? json.data : i))
          );
          setIsEditModalOpen(false);
        }
      } else {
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
      }
    } catch (err) {
      console.error('Error saving institution', err);
    }
  };

  const handleDelete = async (id: string) => {
    if (!confirm('Remove this institution from active registry?')) return;
    try {
      const res = await fetch(`/api/admin/institutions?id=${id}`, { method: 'DELETE' });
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
      i.campusCity.toLowerCase().includes(search.toLowerCase())
  );

  return (
    <AdminShell
      title="Institutions & Campus Registry"
      subtitle="Academic University Partners, Domain Allow-lists & Campus Capacity"
      onRefresh={fetchInstitutions}
      isRefreshing={loading}
    >
      <div className="space-y-8">
        {/* KPI Strip */}
        <div className="grid grid-cols-1 gap-5 sm:grid-cols-3">
          <MetricCard
            title="Registered Campuses"
            value={institutions.length.toString()}
            subtitle="Higher Education"
            isImportant={true}
            icon={Building2}
            iconColor="#5B8A3C"
          />
          <MetricCard
            title="Total Student Seats"
            value={institutions.reduce((a, b) => a + (b.maxCapacity || 0), 0).toLocaleString()}
            subtitle="Campus Capacity"
            icon={Users}
            iconColor="#32ADE6"
          />
          <MetricCard
            title="Domain Verification"
            value="Active"
            subtitle="EDU Allow-list"
            icon={Globe}
            iconColor="#34C759"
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
              placeholder="Search by university name, code, or city..."
              className="w-full rounded-xl border border-[#E2E8DF] dark:border-[#2E3B32] bg-[#F6F8F5] dark:bg-[#222B25] pl-10 pr-4 py-2.5 text-xs text-[#151C16] dark:text-[#F0F4E8] placeholder-[#5F7362]/60 dark:placeholder-[#9BAE9A]/60 outline-none transition-all focus:border-[#5B8A3C]"
            />
          </div>

          <button
            onClick={() => {
              setFormData({
                code: '',
                name: '',
                campusCity: '',
                domain: '',
                departmentsText: '',
                maxCapacity: 3000,
                contactEmail: '',
                status: 'active',
              });
              setIsAddModalOpen(true);
            }}
            className="flex h-10 items-center gap-2 rounded-xl bg-[#5B8A3C] px-4 text-xs font-bold text-white hover:bg-[#4d7532] transition-colors shadow-sm"
          >
            <Plus className="h-4 w-4" />
            <span>Register Campus</span>
          </button>
        </div>

        {/* Institutions Grid */}
        <div className="grid grid-cols-1 md:grid-cols-2 gap-6">
          {filteredInstitutions.map((inst) => (
            <div
              key={inst.id}
              className="rounded-3xl border-2 border-[#5B8A3C] dark:border-[#8EB665] bg-white dark:bg-[#1B231D] p-6 shadow-sm flex flex-col justify-between"
            >
              <div>
                <div className="flex items-start justify-between border-b border-[#E2E8DF] dark:border-[#2E3B32] pb-4">
                  <div className="flex items-center gap-3">
                    <div className="flex h-12 w-12 items-center justify-center rounded-2xl bg-[#5B8A3C] text-sm font-bold text-white shadow-sm">
                      {inst.code}
                    </div>
                    <div>
                      <h3 className="text-base font-bold text-[#151C16] dark:text-[#F0F4E8]">
                        {inst.name}
                      </h3>
                      <div className="mt-1 flex items-center gap-2 text-xs text-[#5F7362] dark:text-[#9BAE9A]">
                        <span className="flex items-center gap-1 font-semibold">
                          <MapPin className="h-3.5 w-3.5 text-[#FF9500]" />
                          <span>{inst.campusCity}</span>
                        </span>
                        <span>·</span>
                        <span className="flex items-center gap-1 font-semibold text-[#5B8A3C] dark:text-[#8EB665]">
                          <Globe className="h-3.5 w-3.5" />
                          <span>{inst.domain}</span>
                        </span>
                      </div>
                    </div>
                  </div>

                  <div className="flex items-center gap-1.5">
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
                          status: inst.status,
                        });
                        setIsEditModalOpen(true);
                      }}
                      className="rounded-lg border border-[#E2E8DF] dark:border-[#2E3B32] p-1.5 text-[#5F7362] dark:text-[#9BAE9A] hover:border-[#5B8A3C] hover:text-[#5B8A3C] transition-colors"
                      title="Edit Campus"
                    >
                      <Edit className="h-3.5 w-3.5" />
                    </button>
                    {institutions.length > 1 && (
                      <button
                        onClick={() => handleDelete(inst.id)}
                        className="rounded-lg border border-[#E2E8DF] dark:border-[#2E3B32] p-1.5 text-[#5F7362] dark:text-[#9BAE9A] hover:border-[#FF453A] hover:text-[#FF453A] transition-colors"
                        title="Delete Campus"
                      >
                        <Trash2 className="h-3.5 w-3.5" />
                      </button>
                    )}
                  </div>
                </div>

                {/* Departments Tag Cloud */}
                <div className="mt-4">
                  <p className="text-[10.5px] font-bold uppercase tracking-wider text-[#5F7362] dark:text-[#9BAE9A]">
                    Departments & Degrees
                  </p>
                  <div className="mt-2 flex flex-wrap gap-1.5">
                    {inst.departments.map((dept) => (
                      <span
                        key={dept}
                        className="rounded-lg border border-[#E2E8DF] dark:border-[#2E3B32] bg-[#F6F8F5] dark:bg-[#222B25] px-2.5 py-1 text-xs font-semibold text-[#151C16] dark:text-[#F0F4E8]"
                      >
                        {dept}
                      </span>
                    ))}
                  </div>
                </div>
              </div>

              {/* Capacity Progress */}
              <div className="mt-6 border-t border-[#E2E8DF] dark:border-[#2E3B32] pt-4">
                <div className="flex items-center justify-between text-xs">
                  <span className="text-[#5F7362] dark:text-[#9BAE9A]">Enrollment Quota</span>
                  <span className="font-bold text-[#151C16] dark:text-[#F0F4E8]">
                    {inst.enrolledStudentsCount} / {inst.maxCapacity} Scholars
                  </span>
                </div>
                <div className="mt-1.5 h-2 w-full rounded-full bg-[#F6F8F5] dark:bg-[#222B25] overflow-hidden border border-[#E2E8DF] dark:border-[#2E3B32]">
                  <div
                    className="h-full rounded-full bg-[#5B8A3C] dark:bg-[#8EB665]"
                    style={{
                      width: `${Math.max(
                        4,
                        Math.round((inst.enrolledStudentsCount / inst.maxCapacity) * 100)
                      )}%`,
                    }}
                  />
                </div>
              </div>
            </div>
          ))}
        </div>

        {/* Modal: Add or Edit Campus */}
        {(isAddModalOpen || isEditModalOpen) && (
          <div className="fixed inset-0 z-50 flex items-center justify-center bg-black/50 p-4 backdrop-blur-xs">
            <div className="w-full max-w-lg rounded-3xl border border-[#E2E8DF] dark:border-[#2E3B32] bg-white dark:bg-[#1B231D] p-6 shadow-xl">
              <div className="flex items-center justify-between border-b border-[#E2E8DF] dark:border-[#2E3B32] pb-3">
                <h3 className="text-base font-bold text-[#151C16] dark:text-[#F0F4E8]">
                  {isEditModalOpen ? 'Edit Campus Profile' : 'Register Campus'}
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

              <form onSubmit={handleSaveInstitution} className="mt-4 space-y-4 text-xs">
                <div className="grid grid-cols-2 gap-3">
                  <div>
                    <label className="font-semibold text-[#5F7362] dark:text-[#9BAE9A]">Campus Code</label>
                    <input
                      type="text"
                      required
                      placeholder="e.g. PTUT"
                      value={formData.code}
                      onChange={(e) => setFormData({ ...formData, code: e.target.value })}
                      className="mt-1.5 w-full rounded-xl border border-[#E2E8DF] dark:border-[#2E3B32] bg-[#F6F8F5] dark:bg-[#222B25] p-2.5 text-xs text-[#151C16] dark:text-[#F0F4E8] outline-none focus:border-[#5B8A3C]"
                    />
                  </div>
                  <div>
                    <label className="font-semibold text-[#5F7362] dark:text-[#9BAE9A]">City</label>
                    <input
                      type="text"
                      required
                      placeholder="e.g. Lahore"
                      value={formData.campusCity}
                      onChange={(e) => setFormData({ ...formData, campusCity: e.target.value })}
                      className="mt-1.5 w-full rounded-xl border border-[#E2E8DF] dark:border-[#2E3B32] bg-[#F6F8F5] dark:bg-[#222B25] p-2.5 text-xs text-[#151C16] dark:text-[#F0F4E8] outline-none focus:border-[#5B8A3C]"
                    />
                  </div>
                </div>

                <div>
                  <label className="font-semibold text-[#5F7362] dark:text-[#9BAE9A]">Institution Full Name</label>
                  <input
                    type="text"
                    required
                    value={formData.name}
                    onChange={(e) => setFormData({ ...formData, name: e.target.value })}
                    className="mt-1.5 w-full rounded-xl border border-[#E2E8DF] dark:border-[#2E3B32] bg-[#F6F8F5] dark:bg-[#222B25] p-2.5 text-xs text-[#151C16] dark:text-[#F0F4E8] outline-none focus:border-[#5B8A3C]"
                  />
                </div>

                <div className="grid grid-cols-2 gap-3">
                  <div>
                    <label className="font-semibold text-[#5F7362] dark:text-[#9BAE9A]">Domain Allow-list</label>
                    <input
                      type="text"
                      required
                      placeholder="students.ptut.edu.pk"
                      value={formData.domain}
                      onChange={(e) => setFormData({ ...formData, domain: e.target.value })}
                      className="mt-1.5 w-full rounded-xl border border-[#E2E8DF] dark:border-[#2E3B32] bg-[#F6F8F5] dark:bg-[#222B25] p-2.5 text-xs text-[#151C16] dark:text-[#F0F4E8] outline-none focus:border-[#5B8A3C]"
                    />
                  </div>
                  <div>
                    <label className="font-semibold text-[#5F7362] dark:text-[#9BAE9A]">Max Seat Capacity</label>
                    <input
                      type="number"
                      required
                      value={formData.maxCapacity}
                      onChange={(e) => setFormData({ ...formData, maxCapacity: parseInt(e.target.value) || 3000 })}
                      className="mt-1.5 w-full rounded-xl border border-[#E2E8DF] dark:border-[#2E3B32] bg-[#F6F8F5] dark:bg-[#222B25] p-2.5 text-xs text-[#151C16] dark:text-[#F0F4E8] outline-none focus:border-[#5B8A3C]"
                    />
                  </div>
                </div>

                <div>
                  <label className="font-semibold text-[#5F7362] dark:text-[#9BAE9A]">
                    Departments (comma separated)
                  </label>
                  <input
                    type="text"
                    required
                    placeholder="Software Engineering, Computer Science, Data Science"
                    value={formData.departmentsText}
                    onChange={(e) => setFormData({ ...formData, departmentsText: e.target.value })}
                    className="mt-1.5 w-full rounded-xl border border-[#E2E8DF] dark:border-[#2E3B32] bg-[#F6F8F5] dark:bg-[#222B25] p-2.5 text-xs text-[#151C16] dark:text-[#F0F4E8] outline-none focus:border-[#5B8A3C]"
                  />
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
                    {isEditModalOpen ? 'Save Changes' : 'Register Campus'}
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
