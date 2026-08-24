export interface JwtPayload {
  sub: string; // user id
  email: string | null;
  type: 'admin' | 'user'; // user type — derived from role
  language?: string;
  role?: string; // persisted user.role ('user' | 'admin'); optional for backwards compat
}
