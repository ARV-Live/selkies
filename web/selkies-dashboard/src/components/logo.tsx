/*
 * This Source Code Form is subject to the terms of the Mozilla Public
 * License, v. 2.0. If a copy of the MPL was not distributed with this
 * file, You can obtain one at https://mozilla.org/MPL/2.0/.
 */

/**
 * The goIRL mark as an inline SVG, in place of the Selkies mark.
 * @module
 */

/** The goIRL brand cyan the mark keeps in both themes. */
const BRAND_CYAN = "#11adc8";

/** The two signal arcs of the goIRL mark (viewBox 0 0 115.67 115.67). */
const MARK_PATHS = [
  "M115.67,21.03V0C51.83,0,.05,51.79,0,115.67h21.02c0-52.26,42.38-94.63,94.64-94.63Z",
  "M115.67,42.06c-40.6,0-73.55,32.97-73.61,73.61h21.03c0-29.02,23.55-52.58,52.58-52.58v-21.03Z",
];

/**
 * The goIRL signal-arc mark. Keeps the name the layouts import it by, so an
 * upstream merge leaves their imports alone.
 * @param props
 * @param props.width
 * @param props.height
 * @param props.className
 * @returns The mark.
 */
export const SelkiesLogo = ({ width = 30, height = 30, className = "", ...props }: { width?: number; height?: number; className?: string } & React.SVGProps<SVGSVGElement>) => (
  <svg
    xmlns="http://www.w3.org/2000/svg"
    viewBox="-12 -12 139.67 139.67"
    width={width}
    height={height}
    className={className}
    role="img"
    aria-label="goIRL"
    {...props}
  >
    <g fill={BRAND_CYAN}>
      {MARK_PATHS.map((d) => <path key={d} d={d} />)}
    </g>
  </svg>
);
