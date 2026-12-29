"""Self-checks for tool/build_stations.py: `python3 -m unittest discover -s tool`."""
import io
import json
import re
import unittest
from unittest import mock

from build_stations import CITIES, COUNTRIES, LIST_CODES, MAX_ICONS, REGIONS, ROOT, STATES, VERIFIED, _check_public, _read, apply_overrides, choose_base, dedupe_by_frequency, from_homepage, keep_in_state, split_country, state_of, unknown_ids, validate_overrides, validate_verified


def station(uid, name="Rádio", url="https://a/stream"):
    return {"stationuuid": uid, "name": name, "url": url, "url_resolved": url}


class OverridesTest(unittest.TestCase):
    def test_hide_rename_stream_and_add(self):
        o = {"hide": ["b"], "rename": {"a": "Nova"}, "stream": {"c": "https://new/s"},
             "add": [{"id": "manual-x", "state": "Bahia", "name": "X", "stream": "https://x/s"},
                     {"id": "manual-y", "state": "Acre", "name": "Y", "stream": "https://y/s"}]}
        out = apply_overrides("Bahia", [station("a"), station("b"), station("c")], o)
        self.assertEqual([s["stationuuid"] for s in out], ["a", "c", "manual-x"])  # order kept, add last
        self.assertEqual(out[0]["name"], "Nova")
        self.assertEqual(out[1]["url_resolved"], "https://new/s")

    def test_input_is_not_modified(self):
        original = [station("a")]
        apply_overrides("Bahia", original, {"rename": {"a": "Nova"}})
        self.assertEqual(original[0]["name"], "Rádio")

    def test_manual_station_from_published_list_is_not_duplicated(self):
        o = {"add": [{"id": "manual-x", "state": "Bahia", "name": "X", "stream": "https://x/s"}]}
        out = apply_overrides("Bahia", [station("manual-x")], o)
        self.assertEqual([s["stationuuid"] for s in out], ["manual-x"])

    def test_valid_file_has_no_errors(self):
        self.assertEqual(validate_overrides({"hide": [], "rename": {}, "stream": {}, "add": []}), [])

    def test_invalid_entries_are_reported(self):
        errors = validate_overrides({
            "hidden": [],
            "stream": {"a": "ftp://x"},
            "add": [{"id": "x", "state": "Bahiaa", "name": "", "stream": "javascript:alert(1)"}],
        })
        joined = " | ".join(errors)
        for expected in ("unknown key", "ftp://x", "manual-", "'state'", "'name'", "'stream'"):
            self.assertIn(expected, joined)

    def test_wrong_types_are_reported_not_crashing(self):
        self.assertTrue(validate_overrides({"stream": [], "rename": [], "add": {}}))

    def test_unknown_ids_ignore_manual_ones(self):
        self.assertEqual(unknown_ids({"hide": ["gone", "manual-x"], "rename": {"a": "A"}}, {"a"}), ["gone"])


class StateTest(unittest.TestCase):
    def test_messy_labels(self):
        self.assertEqual(state_of("Sao Paulo (Brazil)"), "São Paulo")
        self.assertEqual(state_of("Curitiba Paraná"), "Paraná")
        self.assertEqual(state_of("Paraná(Brazil)"), "Paraná")
        self.assertEqual(state_of("Para"), "Pará")
        self.assertEqual(state_of("Mato Grosso do Sul"), "Mato Grosso do Sul")
        self.assertEqual(state_of("Fortaleza"), None)

    def test_other_states_are_dropped_unknown_kept(self):
        stations = [dict(station(str(i)), state=label) for i, label in
                    enumerate(["Pará", "Paraná", "Paraiba", "Belém"])]
        self.assertEqual([s["stationuuid"] for s in keep_in_state(stations, "Pará")], ["0", "3"])


class CountryTest(unittest.TestCase):
    def test_list_files_never_collide(self):
        # A country code equal to a UF (ES, PE) would overwrite that state's file.
        self.assertEqual(len(set(LIST_CODES.values())), len(LIST_CODES))
        self.assertFalse(set(COUNTRIES) & set(STATES.values()))

    def test_regions_split_and_unlabelled_stay_country_wide(self):
        stations = [dict(station(str(i), name=f"R{i}"), state=label) for i, label in
                    enumerate(["California", "", "West Virginia", "Virginia", None])]
        lists = split_country("US", stations)
        self.assertEqual(len(lists["US"]), 5)
        self.assertEqual([s["stationuuid"] for s in lists["US-CA"]], ["0"])
        self.assertEqual([s["stationuuid"] for s in lists["US-VA"]], ["3"])  # not West Virginia
        self.assertEqual(lists["US-TX"], [])
        self.assertEqual([s.get("region") for s in lists["US"]], ["US-CA", None, "US-WV", "US-VA", None])

    def regions(self, code, *stations):
        """Which region lists each station landed in, by position."""
        lists = split_country(code, [{**station(str(i)), "name": f"R{i}", **s} for i, s in enumerate(stations)])
        return [[k for k, v in lists.items() if k != code and any(s["stationuuid"] == str(i) for s in v)]
                for i in range(len(stations))]

    def test_region_from_label_then_city_in_the_name_then_coordinates(self):
        self.assertEqual(self.regions(
            "UY", {"state": "Salto", "name": "Radio Rivera"}, {"name": "Radio Paysandú 1240 AM"},
            {"geo_lat": -34.9, "geo_long": -56.17}, {"name": "Radio Uno"}), [["UY-SA"], ["UY-PA"], ["UY-MO"], []])

    def test_verified_region_beats_every_clue(self):
        lists = split_country("UY", [dict(station("a", name="Radio Rivera"), state="Salto")], {"a": {"region": "UY-MO"}})
        self.assertEqual([k for k, v in lists.items() if v], ["UY", "UY-MO"])

    def test_country_favorites_survive_the_state_limit(self):
        many = [dict(station(str(n), name=f"R{n}"), state="England") for n in range(200)]
        self.assertEqual([len(split_country("GB", many)[k]) for k in ("GB", "GB-ENG")], [150, 150])

    def test_verified_file_is_valid(self):
        self.assertEqual(validate_verified(json.loads(VERIFIED.read_text(encoding="utf-8")) if VERIFIED.exists() else {}), [])
        self.assertEqual(len(validate_verified({"a": {"region": "Montevideo"}, "b": {"logo": True}})), 2)

    def test_middle_of_the_country_coordinates_say_nothing(self):
        spot = {"geo_lat": 6.4238, "geo_long": -66.5897}
        self.assertEqual(self.regions("VE", spot, spot, spot), [[], [], []])

    def test_uk_counties_become_nations(self):
        self.assertEqual(self.regions("GB", {"state": "Kent"}, {"state": "Glasgow City"}, {"state": "Belfast"},
                                      {"state": "Swansea [Abertawe GB-ATA]"}),
                         [["GB-ENG"], ["GB-SCT"], ["GB-NIR"], ["GB-WLS"]])

    def test_app_knows_exactly_the_published_lists(self):
        dart = (ROOT / "lib" / "utils" / "places.dart").read_text(encoding="utf-8")
        app = set(re.findall(r"Region\('([^']+)'", dart)) | set(re.findall(r"Country\('([^']+)'", dart)) - {"BR"}
        self.assertEqual(app, set(LIST_CODES.values()))

    def test_every_city_points_to_a_known_region(self):
        for code, cities in CITIES.items():
            self.assertLessEqual({c[3] for c in cities}, set(REGIONS[code].values()))

    def test_manual_station_can_target_a_country(self):
        o = {"add": [{"id": "manual-uy-x", "state": "UY", "name": "X", "stream": "https://x/s"}]}
        self.assertEqual(validate_overrides(o), [])
        self.assertEqual([s["stationuuid"] for s in apply_overrides("UY", [], o)], ["manual-uy-x"])


class ReadTest(unittest.TestCase):
    def test_stops_at_the_limit_and_at_the_end(self):
        self.assertEqual(_read(io.BytesIO(b"abcdef"), 4, 9), b"abcd")
        self.assertEqual(_read(io.BytesIO(b"abc"), 9, 9), b"abc")

    def test_gives_up_on_an_endless_trickle(self):
        class Trickle:
            def read1(self, _):
                return b"."
        with self.assertRaises(TimeoutError):
            _read(Trickle(), 10**9, 0.01)


class HomepageTest(unittest.TestCase):
    def test_a_page_with_endless_icons_gets_a_few_tries(self):
        page = b'<link rel="icon" href="/i.png">' * 1000
        with mock.patch("build_stations.get", return_value=(page, "")), \
                mock.patch("build_stations.try_url", return_value=None) as tried:
            self.assertIsNone(from_homepage("https://a.example/"))
        self.assertEqual(tried.call_count, MAX_ICONS + 1)  # + /favicon.ico


class DedupeByFrequencyTest(unittest.TestCase):
    def names(self, *names):
        return [s["name"] for s in dedupe_by_frequency([{"name": n} for n in names])]

    def test_same_frequency_and_name_word_merge_keeping_first(self):
        self.assertEqual(self.names("Melodia FM 97.5", "Rádio Melodia 97,5 FM"), ["Melodia FM 97.5"])

    def test_same_frequency_other_station_stays(self):
        names = ("Rádio Seabra FM 104.9", "Rádio Novo Amanhecer 104.9 FM",
                 "Clube FM 96,5 MHz (Belo Horizonte - MG)", "Radio Boa Vista 96.5 Paracatu, MG")
        self.assertEqual(self.names(*names), list(names))

    def test_abroad_ignores_the_owner_suffix(self):
        stations = [{"name": "EXA FM 97.3 (MTY) - 97.3 FM - XHSR-FM - MVS Radio"},
                    {"name": "La Mejor Cuernavaca - 97.3 FM - XHVZ-FM - MVS Radio"},
                    {"name": "La Mejor 97.3 - Online"}]
        self.assertEqual(dedupe_by_frequency(stations, abroad=True), stations[:2])

    def test_same_name_other_frequency_or_none_stays(self):
        names = ("FM O DIA 100.5", "Rádio FM O Dia 99.7 FM", "Rádio Cidade", "Rádio Cidade - drop80")
        self.assertEqual(self.names(*names), list(names))


class NetworkGuardTest(unittest.TestCase):
    def test_internal_addresses_are_refused(self):
        for url in ("http://127.0.0.1/x.png", "http://169.254.169.254/latest", "http://10.0.0.1/",
                    "http://[::1]/", "http://localhost/"):
            with self.assertRaises(ValueError, msg=url):
                _check_public(url)


class ChooseBaseTest(unittest.TestCase):
    published = [station(str(i)) for i in range(10)] + [station("manual-x")]

    def test_fresh_list_wins(self):
        fresh = [station(str(i)) for i in range(8)]
        self.assertEqual(choose_base(fresh, self.published), (fresh, True))

    def test_failed_fetch_keeps_published_without_manual(self):
        base, ok = choose_base(None, self.published)
        self.assertFalse(ok)
        self.assertEqual(len(base), 10)

    def test_list_that_shrank_below_half_keeps_published(self):
        self.assertFalse(choose_base([station("1")] * 4, self.published)[1])
        self.assertFalse(choose_base([], self.published)[1])

    def test_first_run_accepts_anything(self):
        self.assertEqual(choose_base([], []), ([], True))


if __name__ == "__main__":
    unittest.main()
