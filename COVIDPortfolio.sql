Select *
From PortofolioProject..CovidDeaths$
order by 3,4

Select *
From PortofolioProject..CovidVaccinations$
order by 3,4


-- Selecting data to be used 

Select Location, date, total_cases, new_cases, total_deaths, population
From PortofolioProject..CovidDeaths$
order by 1,2


--looking at total cases vs total deaths
--shows survival chance in percent

Select Location, date, total_cases, total_deaths, population, (total_deaths/ total_cases)*100 as DeathPercentage
From PortofolioProject..CovidDeaths$
Where location like '%states%'
order by 1,2

---looking at total cases vs population
--shows what percentage of population got covid

Select Location, date, total_cases, population, (total_cases/ population)*100 as DeathPercentage
From PortofolioProject..CovidDeaths$
Where location like '%states%'
order by 1,2


--looking at countries with highest infection rate compared to population


Select Location, population, MAX(total_cases) as HighestInfectionCount, MAX((total_cases/ population))*100 as PercentPopulationInfected
From PortofolioProject..CovidDeaths$
--Where location like '%states%'
Group by Location, population
order by PercentPopulationInfected desc


--showing countries with the highest death count per population

Select Location,MAX(cast (Total_deaths as int)) as TotalDeathCount
From PortofolioProject..CovidDeaths$
Where continent is not null
Group by Location
order by TotalDeathCount desc


--Deaths per continent

Select continent,MAX(cast (Total_deaths as int)) as TotalDeathCount
From PortofolioProject..CovidDeaths$
Where continent is not null
Group by continent 
order by TotalDeathCount desc


--showing the continent with the highest death count per population

Select continent,MAX (Total_deaths/population)* 100 as DeathPerPopulation
From PortofolioProject..CovidDeaths$
Where continent is not null
Group by continent 
order by DeathPerPopulation desc


--Global numbers

Select SUM (new_cases) as total_cases, SUM(cast(new_deaths as int)) as total_deaths, SUM(cast(new_deaths as int))/SUM(New_Cases)*100 as DeathPercentage
From PortofolioProject..CovidDeaths$
--Where location like '%states%'
where continent is not null
order by 1,2


--Percentage of the population vaccinatted

with Popvsvac (Continent, Location,Date,Population, New_Vaccinations, RoliingPeopleVaccinated)
as
(
select dea.continent, dea.location, dea.date, dea.population,vac.new_vaccinations,
SUM(CONVERT(int, vac.new_vaccinations)) OVER (Partition by  dea.location Order by dea.location, dea.date)
as RollingPeopleVaccinated

from PortofolioProject..CovidDeaths$ dea
Join PortofolioProject..CovidVaccinations$ vac
	on dea.location = vac.location 
	and dea.date = vac.date
where dea.continent is not null	
--order by 2,3
)
Select*, (RoliingPeopleVaccinated/Population)*100 as _Percentage
From PopvsVac 



--TEMP TABLE
Drop Table if exists #PercentPopulationVaccinated
Create Table #PercentPopulationVaccinated
(
Continent nvarchar(255),
Location nvarchar(255),
Date datetime,
Population numeric,
New_vaccinations numeric,
RolllingPeopleVaccinated numeric
)

Insert into #PercentPopulationVaccinated
select dea.continent, dea.location, dea.date, dea.population,vac.new_vaccinations,
SUM(CONVERT(int, vac.new_vaccinations)) OVER (Partition by  dea.location Order by dea.location, dea.date)
as RollingPeopleVaccinated

from PortofolioProject..CovidDeaths$ dea
Join PortofolioProject..CovidVaccinations$ vac
	on dea.location = vac.location 
	and dea.date = vac.date
--where dea.continent is not null	

Select*, (RolllingPeopleVaccinated/Population)*100 
From #PercentPopulationVaccinated

--Creating view to store data for later visualizations

Create view PercentPopulationVaccinated as
select dea.continent, dea.location, dea.date, dea.population,vac.new_vaccinations,
SUM(CONVERT(int, vac.new_vaccinations)) OVER (Partition by  dea.location Order by dea.location, dea.date)
as RollingPeopleVaccinated

from PortofolioProject..CovidDeaths$ dea
Join PortofolioProject..CovidVaccinations$ vac
	on dea.location = vac.location 
	and dea.date = vac.date
where dea.continent is not null	

select* 
From PercentPopulationVaccinated