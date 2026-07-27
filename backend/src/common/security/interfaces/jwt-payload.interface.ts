export interface JwtPayload {
  sub: string; // user/employee id
  email: string | null;
  type: 'admin' | 'employee'; // user type
  language?: string;
}
