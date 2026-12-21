(function (globalScope) {
  "use strict";

  /**
   * Extract a canonical namespaced job key from any supported Czech or international job portal URL.
   * Returns { key, portal, id, legacyId } or null if the URL is not a job detail/application page.
   */
  function extractJobInfo(urlStr) {
    if (!urlStr) return null;
    let u;
    try {
      u = new URL(urlStr);
    } catch (_) {
      return null;
    }

    const host = u.hostname.replace(/^www\./i, "").toLowerCase();
    const path = u.pathname;
    const params = u.searchParams;

    // 1. Jobs.cz (including company subdomains like vzp.jobs.cz) & Teamio & Prace.cz
    if (host === "jobs.cz" || host.endsWith(".jobs.cz")) {
      const m = path.match(/\/(?:rpd|jof|fp)\/(\d+)/i);
      const id = m ? m[1] : (params.get("jobId") || params.get("id") || params.get("adId"));
      if (id && /^\d+$/.test(id)) {
        return { key: `jobs.cz:${id}`, portal: "Jobs.cz", id, legacyId: id };
      }
      // Company career subdomains (e.g. vzp.jobs.cz/detail/..., vzp.jobs.cz/pozice/...)
      if (host !== "jobs.cz") {
        const numInPath = path.match(/\/(\d{6,})(?:\/|$)/);
        if (numInPath) {
          return { key: `jobs.cz:${numInPath[1]}`, portal: host, id: numInPath[1], legacyId: numInPath[1] };
        }
        const cleanPath = path.replace(/\/+$/, "");
        if (cleanPath && !/^\/(?:o-nas|kontakt|gdpr|cookies|ochrana-osobnich-udaju|kariera|volne-pozice)$/i.test(cleanPath)) {
          return { key: `${host}:${cleanPath}`, portal: host, id: cleanPath.split("/").pop() };
        }
      }
      return null;
    }

    if (host === "teamio.com" || host.endsWith(".teamio.com")) {
      const m = path.match(/\/(?:ad|vacancy|response|form)\/([^/?]+)/i) || path.match(/\/(\d{6,})(?:\/|$)/);
      if (m && m[1]) return { key: `teamio:${m[1]}`, portal: "Teamio", id: m[1] };
      return null;
    }

    if (host === "prace.cz" || host.endsWith(".prace.cz")) {
      const m = path.match(/\/(?:nabidka|rpd|jof|fp)\/(\d+)/i);
      if (m) return { key: `prace.cz:${m[1]}`, portal: "Práce.cz", id: m[1] };
      return null;
    }

    // 2. Profesia.cz
    if (host === "profesia.cz" || host.endsWith(".profesia.cz")) {
      const m = path.match(/\/(O\d+)/i) || path.match(/\/(?:prace|praca)\/[^/]+\/(\d+)/i);
      if (m) return { key: `profesia.cz:${m[1]}`, portal: "Profesia.cz", id: m[1] };
      return null;
    }

    // 3. StartupJobs.cz
    if (host === "startupjobs.cz" || host.endsWith(".startupjobs.cz")) {
      const m = path.match(/\/(?:nabidka|offer)\/(\d+)/i);
      if (m) return { key: `startupjobs.cz:${m[1]}`, portal: "StartupJobs.cz", id: m[1] };
      return null;
    }

    // 4. VolnaMista.cz
    if (host === "volnamista.cz" || host.endsWith(".volnamista.cz")) {
      const m = path.match(/\/(?:nabidka-prace|detail|prace)\/([^/]+)/i);
      if (m && m[1]) return { key: `volnamista.cz:${m[1]}`, portal: "VolnáMísta.cz", id: m[1] };
      return null;
    }

    // 5. HitPrace.cz
    if (host === "hitprace.cz" || host.endsWith(".hitprace.cz")) {
      const m = path.match(/\/(?:nabidka|detail|prace)\/([^/]+)/i);
      if (m && m[1]) return { key: `hitprace.cz:${m[1]}`, portal: "HitPráce.cz", id: m[1] };
      return null;
    }

    // 6. JenPrace.cz
    if (host === "jenprace.cz" || host.endsWith(".jenprace.cz")) {
      const m = path.match(/\/(?:nabidka|detail)\/([^/]+)/i);
      if (m && m[1]) return { key: `jenprace.cz:${m[1]}`, portal: "JenPráce.cz", id: m[1] };
      return null;
    }

    // 7. DobráPráce.cz
    if (host === "dobraprace.cz" || host.endsWith(".dobraprace.cz")) {
      const m = path.match(/\/(?:detail|nabidka)\/([^/]+)/i) || path.match(/\/(\d+)-/);
      if (m && m[1]) return { key: `dobraprace.cz:${m[1]}`, portal: "DobráPráce.cz", id: m[1] };
      return null;
    }

    // 8. NaBrigadu.cz / NaBrigadu.info
    if (host === "nabrigadu.cz" || host.endsWith(".nabrigadu.cz") || host === "nabrigadu.info" || host.endsWith(".nabrigadu.info")) {
      const m = path.match(/\/(?:brigada|nabidka|detail)\/([^/]+)/i);
      if (m && m[1]) return { key: `nabrigadu:${m[1]}`, portal: "NaBrigádu", id: m[1] };
      return null;
    }

    // 9. Bazos.cz (e.g. prace.bazos.cz/inzerat/123456789/...)
    if (host === "bazos.cz" || host.endsWith(".bazos.cz")) {
      const m = path.match(/\/inzerat\/(\d+)/i);
      if (m) return { key: `bazos.cz:${m[1]}`, portal: "Bazoš.cz", id: m[1] };
      return null;
    }

    // 10. Cocuma.cz, Fajn-brigady.cz, UradPrace.cz, Atmoskop.cz
    if (host === "cocuma.cz" || host.endsWith(".cocuma.cz")) {
      const m = path.match(/\/(?:job|pozice)\/([^/]+)/i);
      if (m) return { key: `cocuma.cz:${m[1]}`, portal: "Cocuma.cz", id: m[1] };
      return null;
    }
    if (host === "fajn-brigady.cz" || host.endsWith(".fajn-brigady.cz")) {
      const m = path.match(/\/(?:brigady|brigada|detail)\/([^/]+)/i);
      if (m && m[1]) return { key: `fajn-brigady.cz:${m[1]}`, portal: "Fajn-Brigády.cz", id: m[1] };
      return null;
    }
    if (host === "uradprace.cz" || host.endsWith(".uradprace.cz")) {
      const m = path.match(/\/volne-misto\/([^/]+)/i) || path.match(/\/detail\/(\d+)/i);
      if (m) return { key: `uradprace.cz:${m[1]}`, portal: "ÚřadPráce.cz", id: m[1] };
      return null;
    }
    if (host === "atmoskop.cz" || host.endsWith(".atmoskop.cz")) {
      const m = path.match(/\/(?:pozice|nabidka)\/([^/]+)/i);
      if (m) return { key: `atmoskop.cz:${m[1]}`, portal: "Atmoskop.cz", id: m[1] };
      return null;
    }

    // 11. LinkedIn Jobs
    if (host === "linkedin.com" || host.endsWith(".linkedin.com")) {
      const m = path.match(/\/jobs\/view\/(\d+)/i);
      const id = m ? m[1] : params.get("currentJobId");
      if (id && /^\d+$/.test(id)) return { key: `linkedin:${id}`, portal: "LinkedIn", id };
      return null;
    }

    // 12. Indeed (indeed.com, cz.indeed.com, etc.)
    if (host === "indeed.com" || host.endsWith(".indeed.com")) {
      const jk = params.get("jk") || params.get("vjk");
      if (jk) return { key: `indeed:${jk}`, portal: "Indeed", id: jk };
      const m = path.match(/\/(?:viewjob|job)\/([^/?]+)/i);
      if (m) return { key: `indeed:${m[1]}`, portal: "Indeed", id: m[1] };
      return null;
    }

    // 13. Glassdoor
    if (host.includes("glassdoor.")) {
      const jl = params.get("jobListingId");
      if (jl) return { key: `glassdoor:${jl}`, portal: "Glassdoor", id: jl };
      if (/\/job-listing\//i.test(path)) {
        const clean = path.replace(/\.htm.*$/i, "");
        return { key: `glassdoor:${clean}`, portal: "Glassdoor", id: clean.slice(-16) };
      }
      return null;
    }

    // 14. Arc.dev
    if (host === "arc.dev" || host.endsWith(".arc.dev")) {
      const m = path.match(/\/(?:remote-jobs|jobs)\/([^/]+)/i);
      if (m && m[1]) return { key: `arc.dev:${m[1]}`, portal: "Arc.dev", id: m[1] };
      return null;
    }

    // 15. Jobeka (jobeka.com / jobeka.cz)
    if (host === "jobeka.com" || host.endsWith(".jobeka.com") || host === "jobeka.cz" || host.endsWith(".jobeka.cz")) {
      const m = path.match(/\/(?:job|prace|nabidka|detail)\/([^/]+)/i);
      if (m && m[1]) return { key: `jobeka:${m[1]}`, portal: "Jobeka", id: m[1] };
      return null;
    }

    // 16. NoFluffJobs
    if (host === "nofluffjobs.com" || host.endsWith(".nofluffjobs.com")) {
      const m = path.match(/\/(?:[a-z]{2}\/)?job\/([^/]+)/i);
      if (m && m[1]) return { key: `nofluffjobs:${m[1]}`, portal: "NoFluffJobs", id: m[1] };
      return null;
    }

    // 17. Welcome to the Jungle
    if (host === "welcometothejungle.com" || host.endsWith(".welcometothejungle.com")) {
      const m = path.match(/\/companies\/[^/]+\/jobs\/([^/]+)/i);
      if (m && m[1]) return { key: `wttj:${m[1]}`, portal: "WelcomeToTheJungle", id: m[1] };
      return null;
    }

    // 18. Jooble, RemoteOK, WeWorkRemotely, Monster
    if (host === "jooble.org" || host.endsWith(".jooble.org")) {
      const m = path.match(/\/(?:desc|jdp)\/([^/]+)/i);
      if (m) return { key: `jooble:${m[1]}`, portal: "Jooble", id: m[1] };
      return null;
    }
    if (host === "remoteok.com" || host.endsWith(".remoteok.com")) {
      const m = path.match(/\/remote-jobs\/([^/]+)/i);
      if (m) return { key: `remoteok:${m[1]}`, portal: "RemoteOK", id: m[1] };
      return null;
    }
    if (host === "weworkremotely.com" || host.endsWith(".weworkremotely.com")) {
      const m = path.match(/\/remote-jobs\/([^/]+)/i);
      if (m) return { key: `wwr:${m[1]}`, portal: "WeWorkRemotely", id: m[1] };
      return null;
    }
    if (host.includes("monster.")) {
      const m = path.match(/\/job-openings\/([^/]+)/i) || path.match(/\/nabidka\/([^/]+)/i);
      if (m) return { key: `monster:${m[1]}`, portal: "Monster", id: m[1] };
      return null;
    }

    return null;
  }

  globalScope.GIN_PORTALS = { extractJobInfo };
})(typeof self !== "undefined" ? self : window);
