module template_bench;

import benchmark;
import helper;
import std::io;
import std::collections::map;

extern fn void* pcre2_compile(
	char* pattern,
	usz len,
	uint options,
	int* errornumber,
	usz* erroroffset,
	void* ccontext
) @cname("pcre2_compile_8");
extern fn int pcre2_jit_compile(void* code, uint options) @cname("pcre2_jit_compile_8");
extern fn void* pcre2_match_data_create_from_pattern(
	void* code,
	void* ccontext
) @cname("pcre2_match_data_create_from_pattern_8");
extern fn int pcre2_jit_match(
	void* code,
	char* subject,
	usz len,
	usz start_offset,
	uint options,
	void* match_data,
	void* mcontext
) @cname("pcre2_jit_match_8");
extern fn usz* pcre2_get_ovector_pointer(void* match_data) @cname("pcre2_get_ovector_pointer_8");
extern fn void pcre2_code_free(void* code) @cname("pcre2_code_free_8");
extern fn void pcre2_match_data_free(void* match_data) @cname("pcre2_match_data_free_8");

const uint PCRE2_UTF          = 0x00080000;
const uint PCRE2_NO_UTF_CHECK = 0x40000000;
const uint PCRE2_JIT_COMPLETE = 0x00000001;

const String[8] FIRST_NAMES         = { "John", "Jane", "Bob", "Alice", "Charlie", "Diana", "Sarah", "Mike" };
const String[8] LAST_NAMES          = { "Smith", "Johnson", "Brown", "Taylor", "Wilson", "Davis", "Miller", "Jones" };
const String[6] CITIES              = { "New York", "Los Angeles", "Chicago", "Houston", "Phoenix", "San Francisco" };
const String LOREM                  = "Lorem {ipsum} dolor {sit} amet, consectetur adipiscing elit. Sed do eiusmod tempor incididunt ut labore {et} dolore magna aliqua. ";
const String TEMPLATE_REGEX_PATTERN = "{{(.*?)}}";

struct TemplateBaseData
{
	long count;
	uint checksum_val;
	DString text;
	DString rendered;
	HashMap{String, String} vars;
}

fn void template_base_init(TemplateBaseData* base, long count)
{
	base.count = count;
	base.checksum_val = 0;
	base.text = dstring::new(mem);
	base.rendered = dstring::new(mem);
	base.vars.init(mem);
}

fn void template_base_deinit(TemplateBaseData* base)
{
	base.text.free();
	base.rendered.free();
	base.vars.free();
}

fn void prepare_base(TemplateBaseData* base)
{
	base.text.free();
	base.text = dstring::new(mem);
	base.text.reserve((usz)(base.count * 200 + 1));

	base.text.append("<html><body>");
	base.text.append("<h1>{{TITLE}}</h1>");
	base.vars.set("TITLE", "Template title");

	base.text.append("<p>");
	base.text.append(LOREM);
	base.text.append("</p>");
	base.text.append("<table>");

	for (int i = 0; i < (int)base.count; i++)
	{
		if (i % 3 == 0)
		{
			base.text.append("<!-- {comment} -->");
		}

		base.text.append("<tr>");

		base.text.append(string::tformat("<td>{{ FIRST_NAME%d }}</td>", i));
		base.text.append(string::tformat("<td>{{LAST_NAME%d}}</td>", i));
		base.text.append(string::tformat("<td>{{  CITY%d  }}</td>", i));

		base.vars.set(string::tformat("FIRST_NAME%d", i), FIRST_NAMES[i % 8]);
		base.vars.set(string::tformat("LAST_NAME%d", i), LAST_NAMES[i % 8]);
		base.vars.set(string::tformat("CITY%d", i), CITIES[i % 6]);

		base.text.appendf("<td>{balance: %d}</td>", i % 100);
		base.text.append("</tr>\n");
	}

	base.text.append("</table>");
	base.text.append("</body></html>");
}

fn String get_var(TemplateBaseData* base, String key)
{
	String? val = base.vars.get(key);
	if (try v = val) return v;
	return "";
}

struct TemplateRegexData
{
	TemplateBaseData base;
	void* re;
	void* md;
}

fn void template_regex_prepare(Benchmark* self)
{
	TemplateRegexData* data = (TemplateRegexData*)self.data;
	long count              = helper::helper_config_i64(self.name, "count");

	template_base_init(&data.base, count);

	if (!data.re)
	{
		int errornumber;
		usz erroroffset;
		data.re = pcre2_compile(
			(char*)TEMPLATE_REGEX_PATTERN,
			TEMPLATE_REGEX_PATTERN.len,
			PCRE2_UTF | PCRE2_NO_UTF_CHECK,
			&errornumber,
			&erroroffset,
			null
		);
		if (data.re)
		{
			pcre2_jit_compile(data.re, PCRE2_JIT_COMPLETE);
			data.md = pcre2_match_data_create_from_pattern(data.re, null);
		}
	}

	prepare_base(&data.base);
}

fn void template_regex_run(Benchmark* self, int iteration_id)
{
	TemplateRegexData* data = (TemplateRegexData*)self.data;
	TemplateBaseData* base  = &data.base;

	void* re = data.re;
	void* md = data.md;
	if (!re || !md) return;

	String text_view = base.text.str_view();
	if (!text_view.ptr) return;

	base.rendered.free();
	base.rendered = dstring::new(mem);
	base.rendered.reserve((sz)(text_view.len * 2));

	usz last_pos     = 0;
	usz start_offset = 0;

	while (true)
	{
		int rc = pcre2_jit_match(re, text_view.ptr, text_view.len, start_offset, 0, md, null);

		if (rc < 0) break;

		usz* ovector    = pcre2_get_ovector_pointer(md);
		usz match_start = ovector[0];
		usz match_end   = ovector[1];

		if (match_start > last_pos)
		{
			base.rendered.append(text_view[last_pos:match_start - last_pos]);
		}

		usz key_start = ovector[2];
		usz key_end   = ovector[3];

		if (key_end > key_start)
		{
			String key     = text_view[key_start:key_end - key_start];
			String trimmed = key.trim(" ");

			String value = get_var(base, trimmed);
			if (value.len > 0)
			{
				base.rendered.append(value);
			}
		}

		last_pos = match_end;
		start_offset = match_end;
	}

	if (last_pos < text_view.len)
	{
		base.rendered.append(text_view[last_pos:text_view.len - last_pos]);
	}

	base.checksum_val = base.checksum_val + (uint)base.rendered.str_view().len;
}

fn uint template_regex_checksum(Benchmark* self)
{
	TemplateRegexData* data = (TemplateRegexData*)self.data;
	String rendered         = data.base.rendered.str_view();
	return data.base.checksum_val + helper::helper_checksum_string(rendered);
}

fn void template_regex_cleanup(Benchmark* self)
{
	TemplateRegexData* data = (TemplateRegexData*)self.data;

	template_base_deinit(&data.base);

	if (data.md)
	{
		pcre2_match_data_free(data.md);
		data.md = null;
	}
	if (data.re)
	{
		pcre2_code_free(data.re);
		data.re = null;
	}
}

fn Benchmark* template_regex_create() @cname("TemplateRegex_create") @export
{
	Benchmark* bench        = benchmark::benchmark_create("Template::Regex");
	TemplateRegexData* data = mem::new(TemplateRegexData);
	*data = { };

	bench.data = data;
	bench.prepare = (PrepareFn)&template_regex_prepare;
	bench.run = (RunFn)&template_regex_run;
	bench.checksum = (ChecksumFn)&template_regex_checksum;
	bench.cleanup = (CleanupFn)&template_regex_cleanup;

	return bench;
}

struct TemplateParseData
{
	TemplateBaseData base;
}

fn void template_parse_prepare(Benchmark* self)
{
	TemplateParseData* data = (TemplateParseData*)self.data;
	long count              = helper::helper_config_i64(self.name, "count");

	template_base_init(&data.base, count);
	prepare_base(&data.base);
}

fn void template_parse_run(Benchmark* self, int iteration_id)
{
	TemplateParseData* data = (TemplateParseData*)self.data;
	TemplateBaseData* base  = &data.base;

	String text_view = base.text.str_view();
	if (!text_view.ptr) return;

	usz len = text_view.len;

	base.rendered.free();
	base.rendered = dstring::new(mem);
	base.rendered.reserve((sz)(len + len / 2 + 1));

	usz i = 0;
	while (i < len)
	{
		if (i + 1 < len && text_view.ptr[i] == '{' && text_view.ptr[i + 1] == '{')
		{
			usz j = i + 2;
			while (j + 1 < len)
			{
				if (text_view.ptr[j] == '}' && text_view.ptr[j + 1] == '}') break;
				j++;
			}

			if (j + 1 < len)
			{
				usz key_len = j - i - 2;
				String key  = text_view[i + 2:key_len].trim();

				String value = get_var(base, key);
				if (value.len > 0)
				{
					base.rendered.append(value);
				}

				i = j + 2;
				continue;
			}
		}

		base.rendered.append_char(text_view.ptr[i]);
		i++;
	}

	base.checksum_val = base.checksum_val + (uint)base.rendered.str_view().len;
}

fn uint template_parse_checksum(Benchmark* self)
{
	TemplateParseData* data = (TemplateParseData*)self.data;
	String rendered         = data.base.rendered.str_view();
	return data.base.checksum_val + helper::helper_checksum_string(rendered);
}

fn void template_parse_cleanup(Benchmark* self)
{
	TemplateParseData* data = (TemplateParseData*)self.data;
	template_base_deinit(&data.base);
}

fn Benchmark* template_parse_create() @cname("TemplateParse_create") @export
{
	Benchmark* bench        = benchmark::benchmark_create("Template::Parse");
	TemplateParseData* data = mem::new(TemplateParseData);
	*data = { };

	bench.data = data;
	bench.prepare = (PrepareFn)&template_parse_prepare;
	bench.run = (RunFn)&template_parse_run;
	bench.checksum = (ChecksumFn)&template_parse_checksum;
	bench.cleanup = (CleanupFn)&template_parse_cleanup;

	return bench;
}