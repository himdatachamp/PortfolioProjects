USE [Portfolio Project];


SELECT * FROM ..CovidDeaths
Order By 3,4;

SELECT * FROM ..CovidVaccinations
Order By 3,4;

SELECT Location, date, total_cases, new_cases, total_deaths, population
FROM ..CovidDeaths ;

-- Looking at Total_Cases vs Total_Deaths
SELECT 
    Location, 
    date, 
    total_cases, 
    total_deaths, 
    CAST(total_cases AS FLOAT) / CAST(total_deaths AS FLOAT) AS DeathPercentage
FROM ..CovidDeaths
WHERE Location like '%States%' 
ORDER BY total_cases DESC;


-- Looking at Total_Cases vs Population
SELECT 
    Location, 
    date, 
    total_cases, 
    total_deaths, 
    (CAST(total_cases AS FLOAT) / population)*100  AS percentpopulation
FROM ..CovidDeaths
WHERE continent is not null
WHERE Location like '%States%' 

-- Looking at countries with highest infection rate with population 
SELECT 
    Location, 
    population,
    MAX(CAST(total_cases AS FLOAT)) AS max_cases, 
    MAX(CAST(total_deaths AS FLOAT)) AS total_deaths, 
    (MAX(CAST(total_cases AS FLOAT)) / 
     population) * 100 AS percentpopulation
FROM ..CovidDeaths
WHERE continent is not null
GROUP BY Location,population
Order By percentpopulation desc;

--Showing countries with Highest Death Population
SELECT 
    Location,
    population,
    MAX(CAST(total_deaths AS FLOAT)) AS total_deaths, 
    (MAX(CAST(total_deaths AS FLOAT)) / 
     population) * 100 AS percentdeath
FROM ..CovidDeaths
WHERE continent is not null
GROUP BY Location,population
Order By total_deaths desc;

--LETS BREAK IT BY CONTITNENT

USE [Portfolio Project];
SELECT location, 
        MAX(CAST(total_deaths AS FLOAT)) AS total_deaths
   FROM ..CovidDeaths
WHERE continent is null
GROUP BY continent, location
Order By total_deaths desc;

--Command to identify TABLES
SELECT * 
FROM INFORMATION_SCHEMA.TABLES
WHERE TABLE_NAME LIKE '%Covid%';

-- Showing continent with highest death count
SELECT Continent, 
        MAX(CAST(total_deaths AS FLOAT)) AS total_deaths
   FROM ..CovidDeaths
WHERE continent is not null
GROUP BY continent
Order By total_deaths desc;

--GLOBAL NUMBERS
SELECT date, SUM(CAST(new_cases AS INT)) as new_cases, SUM(CAST(new_deaths AS INT)) as new_deaths, 
(SUM(CAST(new_deaths AS FLOAT))/
						SUM(CAST(new_cases AS FLOAT)))*100 AS DeathPercent
FROM ..CovidDeaths
WHERE continent is not null
Group By date
order by 1,2;

SELECT SUM(CAST(new_cases AS INT)) as new_cases, SUM(CAST(new_deaths AS INT)) as new_deaths, 
(SUM(CAST(new_deaths AS FLOAT))/
						SUM(CAST(new_cases AS FLOAT)))*100 AS DeathPercent
FROM ..CovidDeaths
WHERE continent is not null
order by 1,2;

-- Looking at Total Death vs Populations
-- USE CTE
--COALESCE(vac.new_vaccinations, 0),Treats missing vaccinations as 0 instead of NULL

WITH PopvsVac (continent, location, date, population, new_vaccinations, RollingPeopleVaccinated)
AS
(
    SELECT 
        dea.continent,
        dea.location,
        dea.date,
        dea.population,
        vac.new_vaccinations,

        SUM(vac.new_vaccinations)   
		OVER (
            PARTITION BY dea.location 
            ORDER BY dea.date, dea.location
        ) AS RollingPeopleVaccinated

    FROM [Portfolio Project]..CovidDeaths dea
    JOIN [Portfolio Project]..CovidVaccinations vac 
        ON dea.location = vac.location
        AND dea.date = vac.date
    WHERE dea.continent IS NOT NULL
)

SELECT *,
       ((RollingPeopleVaccinated * 1.0) /population) * 100 AS percent_vaccinated
FROM PopvsVac;

--NULLIF(population, 0) Prevents divide-by-zero errors


--TEMP TABLE

DROP TABLE IF EXISTS #PercentPeopleVaccinated
Create Table #PercentPeopleVaccinated
(
Continent nvarchar(255),
Location nvarchar(255),
Date datetime,
Population Numeric,
New_vaccinations numeric,
RollingPeopleVaccinated numeric
)


Insert into #PercentPeopleVaccinated
SELECT 
        dea.continent,
        dea.location,
        dea.date,
        dea.population,
        vac.new_vaccinations,

        SUM(vac.new_vaccinations)   
		OVER (
            PARTITION BY dea.location 
            ORDER BY dea.date, dea.location
        ) AS RollingPeopleVaccinated
				
    FROM [Portfolio Project]..CovidDeaths dea
    JOIN [Portfolio Project]..CovidVaccinations vac 
        ON dea.location = vac.location
        AND dea.date = vac.date
    WHERE dea.continent IS NOT NULL

SELECT*, (RollingPeopleVaccinated/Population) *100
FROM #PercentPeopleVaccinated

--Creating view to store data for later visualization
CREATE VIEW PercentPeopleVaccinated as
SELECT dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations,
 SUM(vac.new_vaccinations)   
		OVER (PARTITION BY dea.location 
            ORDER BY dea.date, dea.location
        ) AS RollingPeopleVaccinated
				
    FROM [Portfolio Project]..CovidDeaths dea
    JOIN [Portfolio Project]..CovidVaccinations vac 
        ON dea.location = vac.location
        AND dea.date = vac.date
    WHERE dea.continent IS NOT NULL
	--Order by 2,3

	SELECT * from PercentPeopleVaccinated