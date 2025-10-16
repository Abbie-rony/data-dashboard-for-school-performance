client/js/dashboard
async function loadSchools() {
  const res = await fetch('/api/schools');
  const schools = await res.json();
  const sel = document.getElementById('schoolSelect');
  schools.forEach(s => {
    const opt = document.createElement('option');
    opt.value = s.id; opt.textContent = s.name;
    sel.appendChild(opt);
  });
  sel.addEventListener('change', () => drawForSchool(sel.value));
  if (schools[0]) drawForSchool(schools[0].id);
}

async function drawForSchool(schoolId) {
  const att = await (await fetch(`/api/analytics/attendance-trend/${schoolId}`)).json();
  const pass = await (await fetch(`/api/analytics/passrates/${schoolId}`)).json();
  // transform & draw charts
  const labels = att.map(r => r.date);
  const present = att.map(r => Number(r.present));
  const enrolled = att.map(r => Number(r.enrolled));

  // attendance chart
  const ctx = document.getElementById('attendanceChart');
  new Chart(ctx, {
    type: 'line',
    data: {
      labels,
      datasets: [
        { label: 'Present', data: present, fill: false },
        { label: 'Enrolled', data: enrolled, fill: false }
      ]
    }
  });

  // pass rate chart
  const ctx2 = document.getElementById('passRateChart');
  new Chart(ctx2, {
    type: 'bar',
    data: {
      labels: pass.map(p => p.subject),
      datasets: [{ label: 'Pass Rate (%)', data: pass.map(p => Number(p.pass_rate)) }]
    }
  });

  // resources
  const resList = document.getElementById('resourcesList');
  const resources = await (await fetch(`/api/schools/${schoolId}/resources`)).json();
  resList.innerHTML = resources.map(r => `<div>${r.resource_type}: ${r.quantity}</div>`).join('');
}

loadSchools();