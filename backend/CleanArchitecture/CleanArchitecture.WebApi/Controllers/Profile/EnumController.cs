using System;
using System.Linq;
using CleanArchitecture.Core.Enums;
using Microsoft.AspNetCore.Mvc;

namespace CleanArchitecture.WebApi.Controllers;

[ApiController]
[Route("api/[controller]")]
public class EnumController : ControllerBase
{
    [HttpGet("universities")]
    public IActionResult GetUniversities()
    {
        var result = Enum.GetValues<Universite>()
            .Select(e => new { id = (int)e, name = FormatEnumName(e.ToString()) })
            .ToList();

        return Ok(result);
    }

    [HttpGet("departments")]
    public IActionResult GetDepartments()
    {
        var result = Enum.GetValues<Departman>()
            .Select(e => new { id = (int)e, name = FormatEnumName(e.ToString()) })
            .ToList();

        return Ok(result);
    }

    [HttpGet("interests")]
    public IActionResult GetInterests()
    {
        var result = Enum.GetValues<Interests>()
            .Select(e => new { id = (int)e, name = FormatEnumName(e.ToString()) })
            .ToList();

        return Ok(result);
    }

    [HttpGet("community-categories")]
    public IActionResult GetCommunityCategories()
    {
        var result = Enum.GetValues<CommunityCategory>()
            .Select(e => new { id = (int)e, name = FormatEnumName(e.ToString()) })
            .ToList();

        return Ok(result);
    }

    private static string FormatEnumName(string name)
    {
        var mappings = new System.Collections.Generic.Dictionary<string, string>
        {
            { "Tip", "Tıp" },
            { "Egitim", "Eğitim" },
            { "Muzik", "Müzik" },
            { "Diger", "Diğer" },
            { "BilgisayarMuhendisligi", "Bilgisayar Mühendisliği" },
            { "YazilimMuhendisligi", "Yazılım Mühendisliği" },
            { "ElektrikElektronikMuhendisligi", "Elektrik-Elektronik Mühendisliği" },
            { "MakineMuhendisligi", "Makine Mühendisliği" },
            { "EndustriMuhendisligi", "Endüstri Mühendisliği" },
            { "InsaatMuhendisligi", "İnşaat Mühendisliği" },
            { "BiyomedikalMuhendisligi", "Biyomedikal Mühendisliği" },
            { "KimyaMuhendisligi", "Kimya Mühendisliği" },
            { "MetalurjiVeMalzemeMuhendisligi", "Metalurji ve Malzeme Mühendisliği" },
            { "VeriBilimi", "Veri Bilimi" },
            { "YapayZekaMuhendisligi", "Yapay Zeka Mühendisliği" },
            { "BilisimSistemleriMuhendisligi", "Bilişim Sistemleri Mühendisliği" },
            { "BilgisayarProgramciligi", "Bilgisayar Programcılığı" },
            { "ElektronikMuhendisligi", "Elektronik Mühendisliği" },
            { "MekatronikMuhendisligi", "Mekatronik Mühendisliği" },
            { "HavacilikVeUzayMuhendisligi", "Havacılık ve Uzay Mühendisliği" },
            { "Isletme", "İşletme" },
            { "Iktisat", "İktisat" },
            { "UluslararasiIliskiler", "Uluslararası İlişkiler" },
            { "DisHekimligi", "Diş Hekimliği" },
            { "Diger", "Diğer" }
        };

        if (mappings.TryGetValue(name, out var formatted)) return formatted;

        return System.Text.RegularExpressions.Regex.Replace(name, "(\\B[A-Z])", " $1");
    }
}