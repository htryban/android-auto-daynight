# Usage: awk -v lat=LAT -v lon=LON -v now=EPOCH -f sun.awk
# Prints: "<state> <sunrise_epoch> <sunset_epoch> <next_transition_epoch>" (state = day|night)
# Sunrise equation (NOAA/ICU-style): sun centre at -0.833 deg (refraction + solar radius), like
# Android's TwilightService. Solar terms are evaluated at the day's transit, so the result for a
# given day doesn't depend on the exact time it is computed.
function asin(x) { return atan2(x, sqrt(1 - x*x)) }
function acos(x) { return atan2(sqrt(1 - x*x), x) }
function sun(t,   d, n, J, M, C, L, transit, dec, cosH, H) {
  d = (t - 946728000) / 86400                      # days since J2000 (2000-01-01 12:00 UTC)
  n = int(d - 0.0009 + lon/360 + 0.5)              # Julian cycle (solar day) nearest t
  J = n + 0.0009 - lon/360                          # approximate solar noon
  M = 6.240059968 + J * 0.01720197                  # mean anomaly
  C = 0.0334196 * sin(M) + 0.000349066 * sin(2*M) + 0.000005236 * sin(3*M)
  L = M + C + 1.796593063 + PI                      # ecliptic longitude
  transit = J + 0.0053 * sin(M) - 0.0069 * sin(2*L)
  dec = asin(sin(L) * sin(0.40927971))
  cosH = (sin(-0.833 * PI/180) - sin(lat*PI/180) * sin(dec)) / (cos(lat*PI/180) * cos(dec))
  if (cosH >= 1)  { RISE = -1; SET = -1; return }   # polar night
  if (cosH <= -1) { RISE = -2; SET = -2; return }   # midnight sun
  H = acos(cosH) / (2*PI)
  RISE = int(946728000 + (transit - H) * 86400)
  SET  = int(946728000 + (transit + H) * 86400)
}
BEGIN {
  PI = atan2(0, -1)
  sun(now)
  # the nearest solar day may be the neighbouring one; walk to the window containing now
  if (RISE > 0 && now < RISE - 43200) sun(now - 86400)
  if (RISE > 0 && now > SET + 43200)  sun(now + 86400)
  if (RISE == -1) { print "night", 0, 0, now + 21600; exit }
  if (RISE == -2) { print "day", 0, 0, now + 21600; exit }
  if (now < RISE)      { st = "night"; nxt = RISE }
  else if (now < SET)  { st = "day";   nxt = SET }
  else                 { st = "night"; r = RISE; s = SET; sun(now + 86400); nxt = RISE; RISE = r; SET = s }
  print st, RISE, SET, nxt
}
