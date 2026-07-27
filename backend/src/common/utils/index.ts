// Utility functions
export function generateId(): string {
  return Math.random().toString(36).substring(2);
}

export function isValidEmail(email: string): boolean {
  const re = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
  return re.test(email);
}
