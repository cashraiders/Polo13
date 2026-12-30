// Keep the limits and daily steps in sync with TideglassSimulation.swift.
const populationLimit = 25_000;
const foodValue = { plant: 4.5, insect: 1.8, animal: 5 };
const preferredTemperature = { plant: 19, insect: 24, animal: 18 };
const sum = values => values.reduce((total, value) => total + value, 0);
const within = (value, low, high) => Number.isFinite(value) && value >= low && value <= high;

function validateSnapshot({ conditions, species }) {
  const { temperature, rainfall, fertility, shelter } = conditions;
  if (!within(temperature, -10, 45) || !within(rainfall, 0, 150) ||
      !within(fertility, 0, 100) || !within(shelter, 0, 100)) throw new TypeError('Invalid conditions');
  if (!Array.isArray(species) || !species.length) throw new TypeError('Invalid roster');
  if (species.length > 128) throw new RangeError('Too many species');

  species.forEach(({ kind, lifespanDays, reproductionRate, foodDemand, diet, cohorts }, index) => {
    if (typeof kind !== 'string' || !Object.hasOwn(foodValue, kind) ||
        !Number.isInteger(lifespanDays) || !within(lifespanDays, 5, 730) ||
        !within(reproductionRate, 0, 0.4) || !within(foodDemand, 0.05, 4)) {
      throw new TypeError('Invalid species');
    }
    if (!Array.isArray(diet) || diet.length >= species.length || (kind === 'plant' && diet.length) ||
        new Set(diet).size !== diet.length ||
        diet.some(i => !Number.isInteger(i) || i === index || i < 0 || i >= species.length)) {
      throw new TypeError('Invalid diet');
    }
    // Lifespan edits can leave older cohorts in place until the next simulated day.
    if (!Array.isArray(cohorts)) throw new TypeError('Invalid cohorts');
    if (cohorts.length > 730) throw new RangeError('Too many cohorts');
    if (cohorts.some(n => !Number.isFinite(n) || n < 0)) throw new TypeError('Invalid population');
    if (Math.round(sum(cohorts)) > populationLimit) throw new RangeError('Population too large');
  });
}

function feeding(species, totals, shelter) {
  const available = species.map(({ kind }, i) =>
    totals[i] * foodValue[kind] * (kind === 'plant' ? 0.62 : 0.67 - shelter * 0.005));
  const requests = species.map(() => []);
  const consumed = species.map(() => 0);
  species.forEach(({ diet, foodDemand }, i) => {
    const food = diet.reduce((total, prey) => total + available[prey], 0);
    const requested = Math.min(totals[i] * foodDemand, food);
    if (requested > 0) {
      for (const prey of diet) requests[prey].push({ consumer: i, amount: requested * (available[prey] / food) });
    }
  });

  // All consumers compete for the same day's supply before any populations change.
  const lost = requests.map((preyRequests, prey) => {
    const demand = preyRequests.reduce((total, request) => total + request.amount, 0);
    if (!demand) return 0;
    const share = Math.min(1, available[prey] / demand);
    for (const { consumer, amount } of preyRequests) consumed[consumer] += amount * share;
    return demand * share / foodValue[species[prey].kind];
  });
  return { consumed, lost };
}

function project({ conditions, species }, days) {
  const { temperature, rainfall, fertility, shelter } = conditions;
  const soil = fertility * 16 + rainfall * 2;
  const waterFit = Math.min(1, rainfall / 62) * (1 - Math.max(0, rainfall - 115) / 100);
  const exposure = 1 - shelter / 100;
  const cohorts = species.map(s => s.cohorts);
  const rows = [];
  for (let day = 0; day <= days; day++) {
    const totals = cohorts.map(sum);
    rows.push(totals.map(Math.round));
    if (day === days) break;

    const { consumed, lost } = feeding(species, totals, shelter);
    let plantDemand = 0;
    let animalLoad = 0;
    species.forEach(({ kind, foodDemand }, i) => {
      if (kind === 'plant') plantDemand += totals[i] * foodDemand;
      else animalLoad += totals[i] * (kind === 'insect' ? 0.35 : 1);
    });
    const soilFit = Math.min(1, fertility / 28) * Math.min(1, soil / Math.max(1, plantDemand));
    const plantRoom = Math.max(0, 1 - plantDemand / Math.max(1, soil));
    const animalRoom = Math.max(0, 1 - animalLoad / (58 + shelter * 3));

    species.forEach(({ kind, lifespanDays, reproductionRate, foodDemand }, i) => {
      if (totals[i] < 0.5) return;
      const fit = Math.max(0, 1 - (Math.abs(temperature - preferredTemperature[kind]) / 38) ** 1.5);
      const foodFit = Math.min(1, consumed[i] / (totals[i] * foodDemand));
      const loss = kind === 'plant'
        ? 0.10 * (1 - fit) + 0.15 * (1 - waterFit) + 0.10 * (1 - soilFit)
        : (1 - foodFit) * 0.23 + (1 - fit) * (0.10 + exposure * 0.05);
      const reproduction = kind === 'plant'
        ? fit * waterFit * soilFit * plantRoom
        : foodFit * fit * (1 - exposure * 0.24) * animalRoom;
      const survival = (1 - loss) * Math.max(0, 1 - lost[i] / totals[i]);
      const previous = cohorts[i];
      const next = new Array(Math.min(lifespanDays, previous.length + 1));
      let survivors = 0;
      for (let age = 1; age < next.length; age++) {
        next[age] = previous[age - 1] * survival;
        survivors += next[age];
      }
      next[0] = Math.min(survivors * reproductionRate * reproduction, Math.max(0, populationLimit - survivors));
      cohorts[i] = survivors + next[0] < 0.5 ? [] : next;
    });
  }
  return rows;
}

export function calculateForecast({ days, baseline, trial }) {
  if (!Number.isInteger(days) || days < 1) throw new TypeError('Invalid duration');
  if (days > 366) throw new RangeError('Forecast too long');
  validateSnapshot(baseline);
  validateSnapshot(trial);
  if (baseline.species.length !== trial.species.length) throw new TypeError('Roster size mismatch');
  return { baseline: project(baseline, days), trial: project(trial, days) };
}
