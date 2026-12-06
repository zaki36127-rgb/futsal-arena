<?php
namespace App\Http\Controllers;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Http\Request;

// Controller dasar: logika CRUD dipakai bersama oleh semua resource
abstract class CrudController extends Controller {
    protected string $model;
    abstract protected function rules(): array;
    protected function with(): array { return []; }

    public function index() { return ($this->model)::with($this->with())->latest()->get(); }
    public function show($id) { return ($this->model)::with($this->with())->findOrFail($id); }

    public function store(Request $r) {
        $d = $r->validate($this->rules());
        return response()->json($this->save(new $this->model, $d)->load($this->with()), 201);
    }

    public function update(Request $r, $id) {
        $row = ($this->model)::findOrFail($id);
        $d = $r->validate($this->rules());
        return $this->save($row, $d)->load($this->with());
    }

    public function destroy($id) {
        ($this->model)::findOrFail($id)->delete();
        return response()->noContent();
    }

    protected function save(Model $row, array $d): Model {
        $row->fill($d)->save();
        return $row;
    }
}
