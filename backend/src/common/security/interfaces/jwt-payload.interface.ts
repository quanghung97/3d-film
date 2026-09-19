export interface JwtPayload {
  sub: string; // user id
  email: string | null;
  type: 'admin' | 'user'; // user type — derived from role
  language?: string;
  role?: string; // persisted user.role ('user' | 'admin'); optional for backwards compat
  // Server-side auth_sessions row id (permanent account deletion, Task 2).
  // Absent on a pre-cutover token — see JwtStrategy's legacy grace path.
  // This design carries no generation/version-counter claim of any kind.
  sid?: string;
}
