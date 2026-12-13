const coverAssignments: Record<string, string> = {
  'the dichotomy of control: what is truly yours': '/covers/toughness1.jpg',
  'stoic emotional regulation: the dichotomy of control': '/covers/toughness2.jpg',
  'the baader-meinhof phenomenon: why your brain tricks you': '/covers/psychology1_(1).jpg',
  'the dark triad: understanding manipulative personalities': '/covers/psychology2.jpg',
  'the halo effect: why attractive people get away with more': '/covers/psychology3.jpg',
  'cognitive biases: the confirmation bias trap': '/covers/psycology4.jpg',
  'the 48 laws of power: never outshine the master': '/covers/psychology5.jpg',
  'machiavellian realism: it is better to be feared than loved': '/covers/psychology6.jpg',
  'mental models: the charlie munger approach to thinking': '/covers/education.jpg',
  'the sunk cost fallacy: knowing when to walk away': '/covers/leader2.jpg',
  'law 3: conceal your intentions': '/covers/power1.jpg',
  'law 15: crush your enemy totally': '/covers/power2.jpg',
  'sun tzu: win without fighting — the supreme art of war': '/covers/strategy2.jpg',
  'the 33 strategies of war: divide and conquer': '/covers/Strategy1.jpg',
  'machiavelli on fortune: is destiny fixed or can you shape it?': '/covers/leader1.jpg',
  'the lion and the fox: knowing when to be each': '/covers/power3.jpg',
  'the law of reciprocity: the hidden currency of influence': '/covers/power4.jpg',
  'the mastery of timing: law 29 — plan all the way to the end': '/covers/psychology7.jpg',
  'obedience to authority: the milgram experiment': '/covers/psychology8.jpg',
  'the richest man in babylon: pay yourself first': '/covers/wealth1.jpg',
  'compound interest: the eighth wonder of the world': '/covers/wealth2.jpg',
  'asymmetric risk: the taleb barbell strategy': '/covers/wealth3.jpg',
  'naval ravikant on leverage: wealth without permission': '/covers/wealth4.jpg',
  'ai and the future of human nature': '/covers/tech1.jpg',
  'the law of accelerating returns': '/covers/tech2.jpg',
  'the singularity: when machine intelligence exceeds human': '/covers/tech3.jpg',
};

export const COVER_URLS = [...new Set(Object.values(coverAssignments))];

export function getCoverUrl(title: string): string | null {
  return coverAssignments[title.trim().toLowerCase()] ?? null;
}
