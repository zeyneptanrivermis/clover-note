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

    private static string FormatEnumName(string name)
    {
        // "BilgisayarMuhendisligi" → "Bilgisayar Mühendisliği"
        return System.Text.RegularExpressions.Regex.Replace(name, "(\\B[A-Z])", " $1");
    }
}