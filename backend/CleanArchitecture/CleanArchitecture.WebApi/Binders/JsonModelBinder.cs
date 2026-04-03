using Microsoft.AspNetCore.Mvc.ModelBinding;
using System;
using System.Text.Json;
using System.Threading.Tasks;

namespace CleanArchitecture.WebApi.Binders
{
    public class JsonModelBinder : IModelBinder
    {
        public Task BindModelAsync(ModelBindingContext bindingContext)
        {
            if (bindingContext == null)
            {
                throw new ArgumentNullException(nameof(bindingContext));
            }

            var valueProviderResult = bindingContext.ValueProvider.GetValue(bindingContext.ModelName);

            if (valueProviderResult == ValueProviderResult.None)
            {
                return Task.CompletedTask;
            }

            bindingContext.ModelState.SetModelValue(bindingContext.ModelName, valueProviderResult);

            var valueAsString = valueProviderResult.FirstValue;

            if (string.IsNullOrEmpty(valueAsString))
            {
                return Task.CompletedTask;
            }

            try
            {
                if (valueAsString.StartsWith("[") && valueAsString.EndsWith("]"))
                {
                    var result = JsonSerializer.Deserialize(valueAsString, bindingContext.ModelType, new JsonSerializerOptions
                    {
                        PropertyNameCaseInsensitive = true
                    });
                    bindingContext.Result = ModelBindingResult.Success(result);
                }
                else
                {
                    // Fallback to comma-separated list
                    var guids = new System.Collections.Generic.List<Guid>();
                    var parts = valueAsString.Split(new[] { ',' }, StringSplitOptions.RemoveEmptyEntries);
                    foreach(var p in parts)
                    {
                        if(Guid.TryParse(p.Trim(), out var parsedGuid))
                            guids.Add(parsedGuid);
                    }
                    if(bindingContext.ModelType == typeof(System.Collections.Generic.List<Guid>))
                    {
                         bindingContext.Result = ModelBindingResult.Success(guids);
                    }
                }
            }
            catch (Exception ex)
            {
                bindingContext.ModelState.TryAddModelError(bindingContext.ModelName, ex.Message);
            }

            return Task.CompletedTask;
        }
    }
}
