import React from 'react';
import { X, SlidersHorizontal } from 'lucide-react';
import { Select, SelectContent, SelectItem, SelectTrigger, SelectValue } from '../ui/select';
import { AnimatePresence, motion } from 'motion/react';

export interface FilterState {
  category: string;
  planningArea: string;
  radiusKm: string;
  hasInterestedNeighbours: boolean;
  sortBy: string;
  source: string;
}

interface Props {
  filters: FilterState;
  onChange: (f: FilterState) => void;
  show: boolean;
  onToggle: () => void;
  resultCount: number;
}

const CATEGORIES = ['All', 'Sports', 'Arts', 'Culture', 'Food', 'Wellness', 'Education', 'Community'];
const PLANNING_AREAS = [
  'All',
  'Ang Mo Kio', 'Bedok', 'Bishan', 'Boon Lay', 'Bukit Batok', 'Bukit Merah',
  'Bukit Panjang', 'Bukit Timah', 'Central Water Catchment', 'Changi', 'Choa Chu Kang',
  'Clementi', 'Downtown Core', 'Geylang', 'Hougang', 'Jurong East', 'Jurong West',
  'Kallang', 'Lim Chu Kang', 'Mandai', 'Marine Parade', 'Museum', 'Newton', 'Novena',
  'Orchard', 'Outram', 'Pasir Ris', 'Paya Lebar', 'Pioneer', 'Punggol', 'Queenstown',
  'River Valley', 'Rochor', 'Seletar', 'Sembawang', 'Sengkang', 'Serangoon',
  'Singapore River', 'Southern Islands', 'Straits View', 'Tampines', 'Tanglin', 'Tengah',
  'Toa Payoh', 'Tuas', 'Western Islands', 'Western Water Catchment', 'Woodlands', 'Yishun',
];
const RADII = [{ value: 'All', label: 'Any distance' }, { value: '1', label: '1 km' },
  { value: '2', label: '2 km' }, { value: '5', label: '5 km' },
  { value: '10', label: '10 km' }, { value: '20', label: '20 km' }];
const SORT_OPTIONS = [{ value: 'recent', label: 'Most recent' }, { value: 'popular', label: 'Most popular' },
  { value: 'upcoming', label: 'Upcoming' }];
const SOURCE_OPTIONS = [
  { value: 'All', label: 'All sources' },
  { value: 'user', label: 'User Created' },
  { value: 'SG Culture Pass', label: 'SG Culture Pass' },
  { value: 'Esplanade Events', label: 'Esplanade' },
  { value: 'The Kallang Events', label: 'The Kallang' },
  { value: 'Eventbrite Singapore Events', label: 'Eventbrite' },
];

const defaultFilters: FilterState = {
  category: 'All', planningArea: 'All', radiusKm: 'All',
  hasInterestedNeighbours: false, sortBy: 'recent', source: 'All',
};

export const FilterPanel: React.FC<Props> = ({ filters, onChange, show, onToggle, resultCount }) => {
  const isFiltered = filters.category !== 'All' || filters.planningArea !== 'All' ||
    filters.radiusKm !== 'All' || filters.hasInterestedNeighbours || filters.source !== 'All';

  return (
    <div className="space-y-2">
      <div className="flex items-center gap-2">
        <button onClick={onToggle}
          className={`flex items-center gap-2 px-3 py-2 rounded-lg text-sm font-medium transition-colors ${
            show ? 'bg-[#5661f6] text-white' : 'bg-gray-100 text-gray-700 hover:bg-gray-200'
          }`}>
          <SlidersHorizontal className="h-4 w-4" />
          Filters
          {isFiltered && <span className="bg-white/30 text-white text-xs px-1.5 py-0.5 rounded-full">•</span>}
        </button>
        <span className="text-sm text-gray-500">{resultCount} activities found</span>
        {isFiltered && (
          <button onClick={() => onChange(defaultFilters)}
            className="ml-auto flex items-center gap-1 text-xs text-[#5661f6] hover:underline">
            <X className="h-3 w-3" /> Clear
          </button>
        )}
      </div>

      <AnimatePresence>
        {show && (
          <motion.div initial={{ height: 0, opacity: 0 }} animate={{ height: 'auto', opacity: 1 }}
            exit={{ height: 0, opacity: 0 }} className="overflow-hidden">
            <div className="grid grid-cols-2 gap-2 pt-1">
              <div>
                <label className="text-xs font-medium text-gray-600 mb-1 block">Category</label>
                <Select value={filters.category} onValueChange={v => onChange({ ...filters, category: v })}>
                  <SelectTrigger className="h-8 text-xs"><SelectValue /></SelectTrigger>
                  <SelectContent className="max-h-48 overflow-y-auto">{CATEGORIES.map(c => <SelectItem key={c} value={c}>{c}</SelectItem>)}</SelectContent>
                </Select>
              </div>
              <div>
                <label className="text-xs font-medium text-gray-600 mb-1 block">Planning Area</label>
                <Select value={filters.planningArea} onValueChange={v => onChange({ ...filters, planningArea: v })}>
                  <SelectTrigger className="h-8 text-xs"><SelectValue /></SelectTrigger>
                  <SelectContent className="max-h-60 overflow-y-auto">{PLANNING_AREAS.map(a => <SelectItem key={a} value={a}>{a}</SelectItem>)}</SelectContent>
                </Select>
              </div>
              <div>
                <label className="text-xs font-medium text-gray-600 mb-1 block">Distance</label>
                <Select value={filters.radiusKm} onValueChange={v => onChange({ ...filters, radiusKm: v })}>
                  <SelectTrigger className="h-8 text-xs"><SelectValue /></SelectTrigger>
                  <SelectContent className="max-h-48 overflow-y-auto">{RADII.map(r => <SelectItem key={r.value} value={r.value}>{r.label}</SelectItem>)}</SelectContent>
                </Select>
              </div>
              <div>
                <label className="text-xs font-medium text-gray-600 mb-1 block">Sort by</label>
                <Select value={filters.sortBy} onValueChange={v => onChange({ ...filters, sortBy: v })}>
                  <SelectTrigger className="h-8 text-xs"><SelectValue /></SelectTrigger>
                  <SelectContent className="max-h-48 overflow-y-auto">{SORT_OPTIONS.map(s => <SelectItem key={s.value} value={s.value}>{s.label}</SelectItem>)}</SelectContent>
                </Select>
              </div>
              <div className="col-span-2">
                <label className="text-xs font-medium text-gray-600 mb-1 block">Source</label>
                <Select value={filters.source} onValueChange={v => onChange({ ...filters, source: v })}>
                  <SelectTrigger className="h-8 text-xs"><SelectValue /></SelectTrigger>
                  <SelectContent className="max-h-48 overflow-y-auto">{SOURCE_OPTIONS.map(s => <SelectItem key={s.value} value={s.value}>{s.label}</SelectItem>)}</SelectContent>
                </Select>
              </div>
            </div>
            <label className="flex items-center gap-2 mt-2 text-sm text-gray-700 cursor-pointer select-none">
              <input type="checkbox" checked={filters.hasInterestedNeighbours}
                onChange={e => onChange({ ...filters, hasInterestedNeighbours: e.target.checked })}
                className="w-4 h-4 accent-[#5661f6]" />
              Only show activities with interested neighbours
            </label>
          </motion.div>
        )}
      </AnimatePresence>
    </div>
  );
};

export default FilterPanel;
