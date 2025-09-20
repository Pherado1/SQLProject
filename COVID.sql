SELECT *
FROM Covid..CovidDeaths
ORDER BY 3,4

--SELECT *
--FROM Covid..CovidVaccinations
--ORDER BY 3,4

SELECT location, date, total_cases, new_cases, total_deaths, population
FROM Covid..CovidDeaths
ORDER BY 1,2

-- Looking at total cases vs total deaths
-- Shows the likelihood of dying if you get COVID in the country

--SELECT location, date, total_cases, total_deaths, (total_deaths/total_cases)* 100 AS DeathPercentage
--FROM Covid..CovidDeaths
--WHERE Location like '%Nigeria%'
--ORDER BY 1,2

--Looking at Total cases vs population
-- Shows what % of population got COVID

SELECT location, date, total_cases, population, (total_cases/population)* 100 AS CovidPercentage
FROM Covid..CovidDeaths
--WHERE Location like '%Nigeria%'
ORDER BY 1,2

-- what country has the highest infection rate compared to population

--SELECT location, population, MAX(total_cases) AS HighestInfectionCount, MAX((total_cases/population))* 100 AS 
--	PercentPoupulationInfected
--FROM Covid..CovidDeaths
----WHERE Location like '%Nigeria%'
--GROUP BY population, location
--ORDER BY PercentPoupulationInfected desc

-- How many people died (Highest country/population)

--SELECT location, MAX(cast(total_deaths as int)) AS TotalDeathCount
--FROM Covid..CovidDeaths
----WHERE Location NOT IN ('World', 'Europe', 'North America', 'European Union', 'South America', 'Africa', 'Asia')
--WHERE continent is NOT NULL
--GROUP BY location
--ORDER BY TotalDeathCount desc

-- Let's break it down by continent

--SELECT location, MAX(cast(total_deaths as int)) AS TotalDeathCount
--FROM Covid..CovidDeaths
----WHERE Location NOT IN ('World', 'Europe', 'North America', 'European Union', 'South America', 'Africa', 'Asia')
--WHERE continent is NULL
--GROUP BY location
--ORDER BY TotalDeathCount desc

-- This is showing continent with highest death count

SELECT continent, MAX(cast(total_deaths as int)) AS TotalDeathCount
FROM Covid..CovidDeaths
--WHERE Location NOT IN ('World', 'Europe', 'North America', 'European Union', 'South America', 'Africa', 'Asia')
WHERE continent is NOT NULL
GROUP BY continent
ORDER BY TotalDeathCount desc

-- Global Numbers by daily count

SELECT date, SUM(new_cases) AS total_Cases, SUM(CAST(new_deaths AS INT)) AS total_deaths, SUM(CAST
(new_deaths AS INT))/SUM(new_cases) *100 as DeathPercentage
FROM Covid..CovidDeaths
WHERE continent is NOT NULL
GROUP BY date
ORDER BY 1,2

-- Global Numbers Total

SELECT SUM(new_cases) AS total_Cases, SUM(CAST(new_deaths AS INT)) AS total_deaths, SUM(CAST
(new_deaths AS INT))/SUM(new_cases) *100 as DeathPercentage
FROM Covid..CovidDeaths
WHERE continent is NOT NULL
ORDER BY 1,2

-- Rolling Count

SELECT dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations
, SUM(CONVERT(int,vac.new_vaccinations)) OVER (Partition by dea.location ORDER BY dea.location,
dea.date) RollingPeopleVac
FROM Covid..CovidDeaths dea
JOIN Covid..CovidVaccinations vac
	ON dea.location = vac.location
	and dea.date = vac.date
WHERE dea.continent IS NOT NULL
ORDER BY 2,3

-- CREATING A CTE SO WE CAN SEE TOTAL VACCINATIONS BY COUNTRY USING "RollingPeopleVac"

WITH PopvsVac (Continent, location, Date, Population, new_vaccinations, RollingPeopleVac)
as
(
SELECT dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations
, SUM(CONVERT(int,vac.new_vaccinations)) OVER (Partition by dea.location ORDER BY dea.location,
dea.date) RollingPeopleVac
FROM Covid..CovidDeaths dea
JOIN Covid..CovidVaccinations vac
	ON dea.location = vac.location
	and dea.date = vac.date
WHERE dea.continent IS NOT NULL
-- ORDER BY 2,3
)

SELECT *, (RollingPeopleVac/Population)*100
FROM PopvsVac

-- TEMP TABLE

DROP TABLE IF EXISTS #PercentPopulationVac
Create Table #PercentPopulationVac
(
Continent nvarchar(255),
Location nvarchar(255),
Date datetime,
Population numeric,
New_vaccinations numeric,
RollingPeopleVac numeric
)

Insert into #PercentPopulationVac
SELECT dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations
, SUM(CONVERT(int,vac.new_vaccinations)) OVER (Partition by dea.location ORDER BY dea.location,
dea.date) RollingPeopleVac
FROM Covid..CovidDeaths dea
JOIN Covid..CovidVaccinations vac
	ON dea.location = vac.location
	and dea.date = vac.date
-- WHERE dea.continent IS NOT NULL
-- ORDER BY 2,3

SELECT *, (RollingPeopleVac/Population)*100
FROM #PercentPopulationVac

-- Creating View to store data for later visualisations

CREATE VIEW PercentPopulationVac as

SELECT dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations
, SUM(CONVERT(int,vac.new_vaccinations)) OVER (Partition by dea.location ORDER BY dea.location,
dea.date) RollingPeopleVac
FROM Covid..CovidDeaths dea
JOIN Covid..CovidVaccinations vac
	ON dea.location = vac.location
	and dea.date = vac.date
	 WHERE dea.continent IS NOT NULL

SELECT *
FROM PercentPopulationVac