using Microsoft.AspNetCore.Mvc;

namespace TabibConnect_BackOffice.Controllers
{
    public class HomeController : Controller
    {
        public IActionResult Index()
        {
            return View();
        }
    }
}
