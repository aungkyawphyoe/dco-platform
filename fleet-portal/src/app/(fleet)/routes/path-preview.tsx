import { useState } from "react";
import { Button } from "@dco/ui/components/button";
import { useFleetCopy } from "@/i18n/context";
import { projectPath, type RoutePoint } from "@/lib/route-path";

export function PathPreview({ path, stops }: { path?: RoutePoint[]; stops: { id: string; name: string }[] }) {
  const copy = useFleetCopy("routes");
  const [zoom, setZoom] = useState(1);
  if (!path?.length) return <p className="text-sm text-ink-caption">{copy.stopsOnly}</p>;
  const points = projectPath(path);
  const markers = points.filter(point => point.stopId);
  return <figure className="min-w-0 space-y-2">
    <figcaption className="flex flex-wrap items-center justify-between gap-2">
      <span className="text-sm font-medium">{copy.plannedPath} · {copy.destination} · {stops.at(-1)?.name}</span>
      <span className="flex gap-1">
        <Button type="button" size="sm" variant="secondary" aria-label={copy.zoomOut} disabled={zoom === 1} onClick={() => setZoom(zoom / 2)}>−</Button>
        <Button type="button" size="sm" variant="secondary" aria-label={copy.zoomIn} disabled={zoom === 8} onClick={() => setZoom(zoom * 2)}>+</Button>
      </span>
    </figcaption>
    <div tabIndex={0} className="h-60 overflow-auto rounded-lg border border-line bg-panel">
      <svg role="img" aria-label={copy.plannedPath} viewBox="0 0 480 240" width={zoom * 100 + "%"} height={zoom * 100 + "%"}>
        <path d="M24 24V216H456 M24 72H456 M24 120H456 M24 168H456 M132 24V216 M240 24V216 M348 24V216 M456 24V216" stroke="currentColor" opacity=".1" fill="none" />
        <polyline points={points.map(p => p.x + "," + p.y).join(" ")} fill="none" stroke="currentColor" className="text-ink" strokeWidth={3 / Math.sqrt(zoom)} strokeLinejoin="round" strokeLinecap="round" />
        <circle cx={points[0].x} cy={points[0].y} r={5 / zoom} fill="#0d9488" />
        {markers.map(({ x, y, stopId }, i) => <g key={stopId} transform={`translate(${x} ${y}) scale(${1 / Math.sqrt(zoom)})`}>
          <title>{stops[i].name}</title>
          <circle r="12" fill={i === markers.length - 1 ? "#fbbf24" : "#0f766e"} />
          <text textAnchor="middle" y="4" fontSize="11" fontWeight="bold" fill={i === markers.length - 1 ? "#111827" : "white"}>{i + 1}</text>
        </g>)}
      </svg>
    </div>
    <p className="text-xs text-ink-caption">{copy.northUp} · {stops.map((s,i) => `${i+1}. ${s.name}`).join(" → ")}</p>
  </figure>;
}
