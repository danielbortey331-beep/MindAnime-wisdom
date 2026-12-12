import type { Post } from '@/lib/supabase';

const coverGroups = {
  psychology: ['/covers/psychology1_(1).jpg', '/covers/psychology2.jpg'],
  wealth: ['/covers/wealth1.jpg', '/covers/wealth2.jpg'],
  technology: ['/covers/tech1.jpg', '/covers/tech2.jpg'],
  powerStrategy: ['/covers/power1.jpg', '/covers/power2.jpg', '/covers/Strategy1.jpg', '/covers/strategy2.jpg'],
  toughness: ['/covers/toughness1.jpg', '/covers/toughness2.jpg'],
  education: ['/covers/education.jpg'],
  leadership: ['/covers/leader1.jpg', '/covers/leader2.jpg'],
} as const;

type CoverGroup = keyof typeof coverGroups;

function getCoverGroup(category: string): CoverGroup {
  const normalized = category.toLowerCase();

  if (normalized.includes('psychology') || normalized.includes('behavior')) return 'psychology';
  if (normalized.includes('wealth') || normalized.includes('economic')) return 'wealth';
  if (normalized.includes('tech') || normalized.includes('singularity') || normalized.includes('future')) return 'technology';
  if (normalized.includes('power') || normalized.includes('strategy') || normalized.includes('business')) return 'powerStrategy';
  if (normalized.includes('toughness')) return 'toughness';
  if (normalized.includes('education') || normalized.includes('learning')) return 'education';
  if (normalized.includes('leadership') || normalized.includes('leader')) return 'leadership';

  return 'psychology';
}

export function getCoverUrl(category: string, position: number): string {
  const covers = coverGroups[getCoverGroup(category)];
  return covers[position % covers.length];
}

export function getCoverAssignments(posts: Array<Pick<Post, 'id' | 'category'>>): Map<string, string> {
  const positions = new Map<CoverGroup, number>();
  const assignments = new Map<string, string>();

  for (const post of posts) {
    const group = getCoverGroup(post.category);
    const position = positions.get(group) ?? 0;
    assignments.set(post.id, getCoverUrl(post.category, position));
    positions.set(group, position + 1);
  }

  return assignments;
}
