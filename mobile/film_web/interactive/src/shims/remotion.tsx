// Lớp chuyển đổi "remotion" cho bản tương tác: code cảnh của phim chỉ cần interpolate/Easing (hàm thuần),
// staticFile, useDelayRender và AbsoluteFill. Không có khái niệm frame ở đây: frame do App tự tính và truyền vào.
import type { CSSProperties, HTMLAttributes } from "react";
import { Easing2, interpolate2 } from "remotion-core";

export const Easing = Easing2;
export const interpolate = interpolate2;

const BASE = import.meta.env.BASE_URL;
export const staticFile = (p: string) => `${BASE}${p.replace(/^\//, "")}`;

// Hàm ổn định (cùng tham chiếu mỗi lần gọi) vì code phim đặt chúng trong deps của useEffect.
const delay = (_label?: string, _opts?: unknown) => 0;
const cont = (_handle?: number) => {};
const cancel = (e: unknown) => console.error("[astara] lỗi nạp tài nguyên", e);
const handle = { delayRender: delay, continueRender: cont, cancelRender: cancel };
export const delayRender = delay;
export const continueRender = cont;
export const cancelRender = cancel;
export const useDelayRender = () => handle;

const fill: CSSProperties = { position: "absolute", top: 0, left: 0, right: 0, bottom: 0, display: "flex", flexDirection: "column" };
export const AbsoluteFill: React.FC<HTMLAttributes<HTMLDivElement>> = ({ style, ...p }) => <div {...p} style={{ ...fill, ...style }} />;
